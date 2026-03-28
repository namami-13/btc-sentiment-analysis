$ErrorActionPreference = 'Stop'

$sentimentPath = 'C:\Users\saxen\Downloads\fear_greed_index.csv'
$traderPath = 'C:\Users\saxen\Downloads\historical_data.csv'
$outputDir = 'C:\Users\saxen\OneDrive\Desktop\project\output'

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null

function New-StatBucket {
    return @{
        Trades        = 0
        RealizedTrades = 0
        WinningTrades = 0
        LosingTrades  = 0
        GrossPnL      = 0.0
        Fees          = 0.0
        NetPnL        = 0.0
        SizeUSD       = 0.0
    }
}

function Update-StatBucket {
    param(
        [hashtable]$Bucket,
        [double]$ClosedPnL,
        [double]$Fee,
        [double]$SizeUSD
    )

    $Bucket.Trades += 1
    $Bucket.GrossPnL += $ClosedPnL
    $Bucket.Fees += $Fee
    $Bucket.NetPnL += ($ClosedPnL - $Fee)
    $Bucket.SizeUSD += $SizeUSD

    if ($ClosedPnL -ne 0) {
        $Bucket.RealizedTrades += 1
        if ($ClosedPnL -gt 0) {
            $Bucket.WinningTrades += 1
        } elseif ($ClosedPnL -lt 0) {
            $Bucket.LosingTrades += 1
        }
    }
}

function Get-OrCreateBucket {
    param(
        [hashtable]$Map,
        [string]$Key
    )

    if (-not $Map.ContainsKey($Key)) {
        $Map[$Key] = New-StatBucket
    }

    return $Map[$Key]
}

function Convert-BucketToRow {
    param(
        [string]$Key,
        [hashtable]$Bucket
    )

    $winRate = 0.0
    if ($Bucket.RealizedTrades -gt 0) {
        $winRate = [math]::Round(($Bucket.WinningTrades / $Bucket.RealizedTrades) * 100, 2)
    }

    $netPerTrade = 0.0
    if ($Bucket.Trades -gt 0) {
        $netPerTrade = [math]::Round($Bucket.NetPnL / $Bucket.Trades, 4)
    }

    $netPer1k = 0.0
    if ($Bucket.SizeUSD -ne 0) {
        $netPer1k = [math]::Round(($Bucket.NetPnL / $Bucket.SizeUSD) * 1000, 4)
    }

    [pscustomobject]@{
        Key            = $Key
        Trades         = $Bucket.Trades
        RealizedTrades = $Bucket.RealizedTrades
        WinningTrades  = $Bucket.WinningTrades
        LosingTrades   = $Bucket.LosingTrades
        GrossPnL       = [math]::Round($Bucket.GrossPnL, 2)
        Fees           = [math]::Round($Bucket.Fees, 2)
        NetPnL         = [math]::Round($Bucket.NetPnL, 2)
        SizeUSD        = [math]::Round($Bucket.SizeUSD, 2)
        WinRatePct     = $winRate
        NetPnLPerTrade = $netPerTrade
        NetPnLPer1kUSD = $netPer1k
    }
}

$sentimentRows = Import-Csv $sentimentPath
$sentimentByDate = @{}
foreach ($row in $sentimentRows) {
    $sentimentByDate[$row.date] = [pscustomobject]@{
        Classification = $row.classification
        Value          = [double]$row.value
    }
}

$traderRows = Import-Csv $traderPath

$summary = [ordered]@{
    TraderRows          = 0
    JoinedRows          = 0
    MissingSentimentRows = 0
    InvalidDateRows     = 0
}

$sentimentStats = @{}
$accountStats = @{}
$accountSentimentStats = @{}
$directionSentimentStats = @{}
$dailyStats = @{}

$minTradeDate = $null
$maxTradeDate = $null

foreach ($row in $traderRows) {
    $summary.TraderRows += 1

    try {
        $tradeDate = [datetime]::ParseExact($row.'Timestamp IST', 'dd-MM-yyyy HH:mm', $null)
    } catch {
        $summary.InvalidDateRows += 1
        continue
    }

    if ($null -eq $minTradeDate -or $tradeDate -lt $minTradeDate) {
        $minTradeDate = $tradeDate
    }

    if ($null -eq $maxTradeDate -or $tradeDate -gt $maxTradeDate) {
        $maxTradeDate = $tradeDate
    }

    $tradeDateKey = $tradeDate.ToString('yyyy-MM-dd')
    if (-not $sentimentByDate.ContainsKey($tradeDateKey)) {
        $summary.MissingSentimentRows += 1
        continue
    }

    $summary.JoinedRows += 1

    $sentiment = $sentimentByDate[$tradeDateKey]
    $classification = [string]$sentiment.Classification
    $direction = if ([string]::IsNullOrWhiteSpace($row.Direction)) { 'Unknown' } else { [string]$row.Direction }
    $account = [string]$row.Account
    $closedPnL = [double]$row.'Closed PnL'
    $fee = [double]$row.Fee
    $sizeUSD = [double]$row.'Size USD'

    Update-StatBucket -Bucket (Get-OrCreateBucket -Map $sentimentStats -Key $classification) -ClosedPnL $closedPnL -Fee $fee -SizeUSD $sizeUSD
    Update-StatBucket -Bucket (Get-OrCreateBucket -Map $accountStats -Key $account) -ClosedPnL $closedPnL -Fee $fee -SizeUSD $sizeUSD
    Update-StatBucket -Bucket (Get-OrCreateBucket -Map $accountSentimentStats -Key ($account + '|' + $classification)) -ClosedPnL $closedPnL -Fee $fee -SizeUSD $sizeUSD
    Update-StatBucket -Bucket (Get-OrCreateBucket -Map $directionSentimentStats -Key ($direction + '|' + $classification)) -ClosedPnL $closedPnL -Fee $fee -SizeUSD $sizeUSD
    Update-StatBucket -Bucket (Get-OrCreateBucket -Map $dailyStats -Key ($tradeDateKey + '|' + $classification)) -ClosedPnL $closedPnL -Fee $fee -SizeUSD $sizeUSD
}

$sentimentSummary = @(foreach ($key in $sentimentStats.Keys) {
    Convert-BucketToRow -Key $key -Bucket $sentimentStats[$key]
}) | Sort-Object NetPnL -Descending

$accountSummary = @(foreach ($key in $accountStats.Keys) {
    Convert-BucketToRow -Key $key -Bucket $accountStats[$key]
}) | Sort-Object NetPnL -Descending

$accountSentimentSummary = @(foreach ($key in $accountSentimentStats.Keys) {
    $parts = $key.Split('|')
    $row = Convert-BucketToRow -Key $key -Bucket $accountSentimentStats[$key]
    [pscustomobject]@{
        Account        = $parts[0]
        Classification = $parts[1]
        Trades         = $row.Trades
        RealizedTrades = $row.RealizedTrades
        WinningTrades  = $row.WinningTrades
        LosingTrades   = $row.LosingTrades
        GrossPnL       = $row.GrossPnL
        Fees           = $row.Fees
        NetPnL         = $row.NetPnL
        SizeUSD        = $row.SizeUSD
        WinRatePct     = $row.WinRatePct
        NetPnLPerTrade = $row.NetPnLPerTrade
        NetPnLPer1kUSD = $row.NetPnLPer1kUSD
    }
}) | Sort-Object NetPnL -Descending

$directionSentimentSummary = @(foreach ($key in $directionSentimentStats.Keys) {
    $parts = $key.Split('|')
    $row = Convert-BucketToRow -Key $key -Bucket $directionSentimentStats[$key]
    [pscustomobject]@{
        Direction      = $parts[0]
        Classification = $parts[1]
        Trades         = $row.Trades
        RealizedTrades = $row.RealizedTrades
        WinningTrades  = $row.WinningTrades
        LosingTrades   = $row.LosingTrades
        GrossPnL       = $row.GrossPnL
        Fees           = $row.Fees
        NetPnL         = $row.NetPnL
        SizeUSD        = $row.SizeUSD
        WinRatePct     = $row.WinRatePct
        NetPnLPerTrade = $row.NetPnLPerTrade
        NetPnLPer1kUSD = $row.NetPnLPer1kUSD
    }
}) | Sort-Object NetPnL -Descending

$dailySummary = @(foreach ($key in $dailyStats.Keys) {
    $parts = $key.Split('|')
    $row = Convert-BucketToRow -Key $key -Bucket $dailyStats[$key]
    [pscustomobject]@{
        Date           = $parts[0]
        Classification = $parts[1]
        Trades         = $row.Trades
        RealizedTrades = $row.RealizedTrades
        NetPnL         = $row.NetPnL
        WinRatePct     = $row.WinRatePct
        NetPnLPerTrade = $row.NetPnLPerTrade
        NetPnLPer1kUSD = $row.NetPnLPer1kUSD
    }
}) | Sort-Object Date, Classification

$sentimentSummary | Export-Csv (Join-Path $outputDir 'sentiment_summary.csv') -NoTypeInformation
$accountSummary | Export-Csv (Join-Path $outputDir 'account_summary.csv') -NoTypeInformation
$accountSentimentSummary | Export-Csv (Join-Path $outputDir 'account_sentiment_summary.csv') -NoTypeInformation
$directionSentimentSummary | Export-Csv (Join-Path $outputDir 'direction_sentiment_summary.csv') -NoTypeInformation
$dailySummary | Export-Csv (Join-Path $outputDir 'daily_sentiment_summary.csv') -NoTypeInformation

$topAccounts = $accountSummary | Select-Object -First 5
$bottomAccounts = $accountSummary | Sort-Object NetPnL | Select-Object -First 5
$bestSentiment = $sentimentSummary | Select-Object -First 1
$worstSentiment = $sentimentSummary | Sort-Object NetPnL | Select-Object -First 1
$mostEfficientSentiment = $sentimentSummary | Sort-Object NetPnLPer1kUSD -Descending | Select-Object -First 1
$leastEfficientSentiment = $sentimentSummary | Sort-Object NetPnLPer1kUSD | Select-Object -First 1
$directionCandidates = $directionSentimentSummary | Where-Object { $_.Trades -ge 100 }
$bestDirection = $directionCandidates | Sort-Object NetPnLPer1kUSD -Descending | Select-Object -First 3
$worstDirection = $directionCandidates | Sort-Object NetPnLPer1kUSD | Select-Object -First 3

$accountSentimentWinners = $accountSentimentSummary | Where-Object { $_.Trades -ge 500 } | Sort-Object NetPnLPer1kUSD -Descending | Select-Object -First 5
$accountSentimentLosers = $accountSentimentSummary | Where-Object { $_.Trades -ge 500 } | Sort-Object NetPnLPer1kUSD | Select-Object -First 5

$reportLines = New-Object System.Collections.Generic.List[string]
$reportLines.Add('# Trader Performance vs Bitcoin Market Sentiment')
$reportLines.Add('')
$reportLines.Add('## Dataset Overview')
$reportLines.Add('')
$reportLines.Add(('- Sentiment rows: {0}' -f $sentimentRows.Count))
$reportLines.Add(('- Trader rows: {0}' -f $summary.TraderRows))
$reportLines.Add(('- Joined rows with matching sentiment: {0}' -f $summary.JoinedRows))
$reportLines.Add(('- Trader rows missing a sentiment match: {0}' -f $summary.MissingSentimentRows))
$reportLines.Add(('- Invalid timestamp rows: {0}' -f $summary.InvalidDateRows))
$reportLines.Add(('- Trade date coverage from trader file: {0} to {1}' -f $minTradeDate.ToString('yyyy-MM-dd'), $maxTradeDate.ToString('yyyy-MM-dd')))
$reportLines.Add('- Important note: although the assignment text suggests 2024 trader data, the provided `Timestamp IST` values span May 2023 through May 2025, and the analysis uses the observed dates in the file.')
$reportLines.Add('')
$reportLines.Add('## Key Findings')
$reportLines.Add('')
$reportLines.Add('- All five sentiment regimes were net profitable in aggregate, but the amount of profit per dollar traded varied significantly.')
$reportLines.Add(('- Best sentiment regime by total net PnL: **{0}** with net PnL of **{1:N2}** and win rate of **{2}%**.' -f $bestSentiment.Key, $bestSentiment.NetPnL, $bestSentiment.WinRatePct))
$reportLines.Add(('- Worst sentiment regime by total net PnL: **{0}** with net PnL of **{1:N2}** and win rate of **{2}%**.' -f $worstSentiment.Key, $worstSentiment.NetPnL, $worstSentiment.WinRatePct))
$reportLines.Add(('- Best capital efficiency came during **{0}** at **{1}** net PnL per $1,000 traded.' -f $mostEfficientSentiment.Key, $mostEfficientSentiment.NetPnLPer1kUSD))
$reportLines.Add(('- Weakest capital efficiency came during **{0}** at **{1}** net PnL per $1,000 traded.' -f $leastEfficientSentiment.Key, $leastEfficientSentiment.NetPnLPer1kUSD))
$reportLines.Add('- Opening actions such as `Open Long` and `Open Short` often show zero realized PnL and negative net because fees are booked immediately while profit is realized only when the position closes.')
$reportLines.Add('- Fees are material, so the report uses **net PnL = closed PnL - fees** for decision-oriented comparisons.')
$reportLines.Add('')
$reportLines.Add('## Sentiment Summary')
$reportLines.Add('')
$reportLines.Add('| Sentiment | Trades | Realized Trades | Win Rate % | Gross PnL | Fees | Net PnL | Net PnL / Trade | Net PnL / $1k Traded |')
$reportLines.Add('| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |')
foreach ($row in ($sentimentSummary | Sort-Object NetPnL -Descending)) {
    $reportLines.Add(('| {0} | {1} | {2} | {3} | {4:N2} | {5:N2} | {6:N2} | {7} | {8} |' -f $row.Key, $row.Trades, $row.RealizedTrades, $row.WinRatePct, $row.GrossPnL, $row.Fees, $row.NetPnL, $row.NetPnLPerTrade, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('## Top Accounts')
$reportLines.Add('')
$reportLines.Add('| Account | Trades | Realized Trades | Win Rate % | Net PnL | Net PnL / $1k Traded |')
$reportLines.Add('| --- | ---: | ---: | ---: | ---: | ---: |')
foreach ($row in $topAccounts) {
    $reportLines.Add(('| {0} | {1} | {2} | {3} | {4:N2} | {5} |' -f $row.Key, $row.Trades, $row.RealizedTrades, $row.WinRatePct, $row.NetPnL, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('## Bottom Accounts')
$reportLines.Add('')
$reportLines.Add('| Account | Trades | Realized Trades | Win Rate % | Net PnL | Net PnL / $1k Traded |')
$reportLines.Add('| --- | ---: | ---: | ---: | ---: | ---: |')
foreach ($row in $bottomAccounts) {
    $reportLines.Add(('| {0} | {1} | {2} | {3} | {4:N2} | {5} |' -f $row.Key, $row.Trades, $row.RealizedTrades, $row.WinRatePct, $row.NetPnL, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('## Directional Patterns')
$reportLines.Add('')
$reportLines.Add('Top direction-plus-sentiment combinations by capital efficiency:')
foreach ($row in $bestDirection) {
    $reportLines.Add(('- {0} during **{1}**: net PnL **{2:N2}**, win rate **{3}%**, efficiency **{4}** net PnL per $1,000 traded.' -f $row.Direction, $row.Classification, $row.NetPnL, $row.WinRatePct, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('Weakest direction-plus-sentiment combinations by capital efficiency:')
foreach ($row in $worstDirection) {
    $reportLines.Add(('- {0} during **{1}**: net PnL **{2:N2}**, win rate **{3}%**, efficiency **{4}** net PnL per $1,000 traded.' -f $row.Direction, $row.Classification, $row.NetPnL, $row.WinRatePct, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('## Hidden Patterns')
$reportLines.Add('')
$reportLines.Add('Most efficient account and sentiment combinations with at least 500 trades:')
foreach ($row in $accountSentimentWinners) {
    $reportLines.Add(('- {0} in **{1}**: {2} trades, net PnL **{3:N2}**, win rate **{4}%**, efficiency **{5}**.' -f $row.Account, $row.Classification, $row.Trades, $row.NetPnL, $row.WinRatePct, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('Least efficient account and sentiment combinations with at least 500 trades:')
foreach ($row in $accountSentimentLosers) {
    $reportLines.Add(('- {0} in **{1}**: {2} trades, net PnL **{3:N2}**, win rate **{4}%**, efficiency **{5}**.' -f $row.Account, $row.Classification, $row.Trades, $row.NetPnL, $row.WinRatePct, $row.NetPnLPer1kUSD))
}
$reportLines.Add('')
$reportLines.Add('## Strategy Implications')
$reportLines.Add('')
$reportLines.Add('- Favor strategies that behave like the high-efficiency combinations in `Extreme Greed` and `Fear`, where the dataset shows the strongest net outcome per unit of capital traded.')
$reportLines.Add('- Treat fee drag as a first-class constraint. Some regimes generate decent gross PnL but lose a noticeable share of edge after transaction costs.')
$reportLines.Add('- Segment traders by market regime before copying or ranking them. A strong account overall can still underperform badly in a specific sentiment environment.')
$reportLines.Add('- Use the exported CSVs to build a screening layer that selects accounts conditionally on the current Fear and Greed regime rather than using a single static leaderboard.')

$reportPath = Join-Path $outputDir 'analysis_report.md'
Set-Content -Path $reportPath -Value $reportLines -Encoding ascii

Write-Output ('Report written to: ' + $reportPath)
Write-Output ('Sentiment summary written to: ' + (Join-Path $outputDir 'sentiment_summary.csv'))
Write-Output ('Account summary written to: ' + (Join-Path $outputDir 'account_summary.csv'))
Write-Output ('Account sentiment summary written to: ' + (Join-Path $outputDir 'account_sentiment_summary.csv'))
Write-Output ('Direction sentiment summary written to: ' + (Join-Path $outputDir 'direction_sentiment_summary.csv'))
