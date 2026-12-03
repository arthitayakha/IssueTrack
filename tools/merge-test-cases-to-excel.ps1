$ErrorActionPreference = 'Stop'

$repo = (Get-Location).Path
$docs = Join-Path $repo 'docs'
$workbookPath = Join-Path $docs 'test case.xlsx'

function Split-MarkdownRow([string]$line) {
    $value = $line.Trim()
    if ($value.StartsWith('|')) { $value = $value.Substring(1) }
    if ($value.EndsWith('|')) { $value = $value.Substring(0, $value.Length - 1) }
    return @($value.Split('|') | ForEach-Object { $_.Trim() })
}

function Clean-Cell([string]$value) {
    if ($null -eq $value) { return '' }
    $value = $value -replace '<br\s*/?>', "`n"
    $value = $value -replace '\*\*', ''
    $value = $value -replace '`', ''
    return $value.Trim()
}

$cases = [ordered]@{}
$markdownFiles = Get-ChildItem -LiteralPath $docs -Filter '*.md' -File |
    Where-Object { $_.Name -notin @('README.md', '00-test-case-guide.md', '10-test-data-and-environments.md') }

foreach ($file in $markdownFiles) {
    $lines = Get-Content -LiteralPath $file.FullName -Encoding UTF8
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch '^\|.*Test Case ID.*\|') { continue }
        if ($i + 1 -ge $lines.Count -or $lines[$i + 1] -notmatch '^\|\s*-+') { continue }

        $headers = Split-MarkdownRow $lines[$i]
        $index = @{}
        for ($h = 0; $h -lt $headers.Count; $h++) { $index[$headers[$h]] = $h }

        $j = $i + 2
        while ($j -lt $lines.Count -and $lines[$j] -match '^\|') {
            $cells = Split-MarkdownRow $lines[$j]
            if ($cells.Count -ge $headers.Count) {
                $id = Clean-Cell $cells[$index['Test Case ID']]
                if ($id) {
                    $record = [ordered]@{
                        Module = Clean-Cell $cells[$index['Module']]
                        Scenario = Clean-Cell $cells[$index['Test Scenario Name']]
                        Id = $id
                        Name = Clean-Cell $cells[$index['Test Case Name']]
                        Steps = Clean-Cell $cells[$index['Test Step']]
                        Prerequisite = Clean-Cell $cells[$index['Prerequisite']]
                        Expected = Clean-Cell $cells[$index['Expected result']]
                        Status = Clean-Cell $cells[$index['Test status']]
                    }

                    if (-not $cases.Contains($id)) {
                        $cases[$id] = $record
                    } else {
                        $old = $cases[$id]
                        foreach ($key in @('Module', 'Scenario', 'Name', 'Steps', 'Prerequisite', 'Expected', 'Status')) {
                            if (-not $old[$key] -and $record[$key]) { $old[$key] = $record[$key] }
                        }
                    }
                }
            }
            $j++
        }
        $i = $j - 1
    }
}

$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false
$book = $null
try {
    $book = $excel.Workbooks.Open($workbookPath)
    $sheet = $book.Worksheets.Item(1)

    $headers = @{}
    for ($col = 1; $col -le 10; $col++) {
        $header = [string]$sheet.Cells.Item(1, $col).Value2
        if ($header) { $headers[$header.Trim()] = $col }
    }

    $existing = @{}
    $lastRow = $sheet.Cells($sheet.Rows.Count, 2).End(-4162).Row
    for ($row = 2; $row -le $lastRow; $row++) {
        $id = [string]$sheet.Cells.Item($row, $headers['Test Case ID']).Value2
        if ($id) {
            $existing[$id.Trim()] = [ordered]@{
                Status = [string]$sheet.Cells.Item($row, $headers['Test status']).Value2
                Severity = [string]$sheet.Cells.Item($row, $headers['Severity']).Value2
                Priority = [string]$sheet.Cells.Item($row, $headers['Priority']).Value2
            }
        }
    }

    if ($lastRow -ge 2) {
        $sheet.Range("A2:J$lastRow").ClearContents()
    }

    $row = 2
    foreach ($record in $cases.Values) {
        $old = $existing[$record.Id]
        $status = if ($old -and $old.Status) { $old.Status } else { $record.Status }
        $sheet.Cells.Item($row, $headers['Module']).Value2 = $record.Module
        $sheet.Cells.Item($row, $headers['Test Case ID']).Value2 = $record.Id
        $sheet.Cells.Item($row, $headers['Test Title']).Value2 = $record.Scenario
        $sheet.Cells.Item($row, $headers['Test Case Name']).Value2 = $record.Name
        $sheet.Cells.Item($row, $headers['Test Step']).Value2 = $record.Steps
        $sheet.Cells.Item($row, $headers['Prerequisite']).Value2 = $record.Prerequisite
        $sheet.Cells.Item($row, $headers['Expected result']).Value2 = $record.Expected
        $sheet.Cells.Item($row, $headers['Test status']).Value2 = $status
        $sheet.Cells.Item($row, $headers['Severity']).Value2 = if ($old) { $old.Severity } else { '' }
        $sheet.Cells.Item($row, $headers['Priority']).Value2 = if ($old) { $old.Priority } else { '' }
        $row++
    }

    $lastWritten = $row - 1
    if ($lastWritten -ge 2) {
        $range = $sheet.Range("A2:J$lastWritten")
        $range.WrapText = $true
        $range.VerticalAlignment = -4160
        $sheet.Columns.Item($headers['Test Step']).ColumnWidth = 48
        $sheet.Columns.Item($headers['Expected result']).ColumnWidth = 55
        $sheet.Columns.Item($headers['Test Case Name']).ColumnWidth = 34
        $sheet.Columns.Item($headers['Test Title']).ColumnWidth = 24
        $sheet.Rows("2:$lastWritten").AutoFit()
    }

    $book.Save()
    Write-Output ("Merged {0} unique test cases into {1}" -f $cases.Count, $workbookPath)
} finally {
    if ($book) { $book.Close($true) }
    $excel.Quit()
    [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($sheet)
    [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel)
}
