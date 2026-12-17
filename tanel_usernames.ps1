<#
.SYNOPSIS
    2. skript - kasutajanime moodustamine (PowerShell 7).
.DESCRIPTION
    Loeb käsurealt etteantud CSV-faili, moodustab igale inimesele kasutajanime
    kujul eesnimi.perenimi (väiketähtedes, ilma tühikute, sidekriipsude ja täpitähtedeta),
    kontrollib kasutajanime pikkust (> 20 märgi korral kuvab hoiatuse) ning salvestab
    tulemuse uude CSV-faili.
#>

param(
    [Parameter(Position = 0)]
    [string]$InputFile,

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

# 1. Kontrolli, et failinimi oleks käsurealt antud (täpselt üks argument)
if ([string]::IsNullOrWhiteSpace($InputFile)) {
    [Console]::Error.WriteLine("Viga: Käsurealt tuleb anda sisendiks CSV-faili nimi.")
    [Console]::Error.WriteLine("Kasutamine: pwsh .\tanel_usernames.ps1 <sisendfail.csv>")
    exit 1
}

if ($null -ne $ExtraArgs -and $ExtraArgs.Count -gt 0) {
    [Console]::Error.WriteLine("Viga: Anna käsurealt täpselt üks CSV-faili nimi.")
    [Console]::Error.WriteLine("Kasutamine: pwsh .\tanel_usernames.ps1 <sisendfail.csv>")
    exit 1
}

# 2. Kontrolli, et etteantud fail oleks olemas
if (-not (Test-Path -LiteralPath $InputFile -PathType Leaf)) {
    [Console]::Error.WriteLine("Viga: Etteantud faili '$InputFile' ei leitud.")
    exit 1
}

function Format-UsernamePart {
    param(
        [string]$Text
    )

    if ([string]::IsNullOrEmpty($Text)) {
        return ""
    }

    # Teisenda väikesteks tähtedeks
    $cleaned = $Text.ToLowerInvariant()

    # Eemalda tühikud ja sidekriipsud
    $cleaned = $cleaned -replace '[\s\-\u2013\u2014]', ''

    # Asenda eritähed, mis Unicode FormD abil otse ei lagune
    $cleaned = $cleaned.Replace([string][char]0x00DF, 'ss') # ß -> ss
    $cleaned = $cleaned.Replace([string][char]0x00E6, 'ae') # æ -> ae
    $cleaned = $cleaned.Replace([string][char]0x0153, 'oe') # œ -> oe
    $cleaned = $cleaned.Replace([string][char]0x00F8, 'o')  # ø -> o
    $cleaned = $cleaned.Replace([string][char]0x0142, 'l')  # ł -> l
    $cleaned = $cleaned.Replace([string][char]0x0111, 'd')  # đ -> d
    $cleaned = $cleaned.Replace([string][char]0x00F0, 'd')  # ð -> d
    $cleaned = $cleaned.Replace([string][char]0x00FE, 'th') # þ -> th
    $cleaned = $cleaned.Replace([string][char]0x0131, 'i')  # ı -> i

    # Asenda kõik täpitähed (õ, ä, ö, ü, š, ž, ā, ē, î, û, ļ, ņ jt) ilma diakriitikuta tähtedega
    $normalized = $cleaned.Normalize([System.Text.NormalizationForm]::FormD)
    $sb = [System.Text.StringBuilder]::new()
    foreach ($ch in $normalized.ToCharArray()) {
        $category = [System.Globalization.CharUnicodeInfo]::GetUnicodeCategory($ch)
        if ($category -ne [System.Globalization.UnicodeCategory]::NonSpacingMark) {
            [void]$sb.Append($ch)
        }
    }

    return $sb.ToString().Normalize([System.Text.NormalizationForm]::FormC)
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputDir = Split-Path -Parent $resolvedInput

$outputFileName = "usernames.csv"
$outputPath = Join-Path -Path $inputDir -ChildPath $outputFileName
if ($resolvedInput -eq $outputPath) {
    $outputFileName = "usernames_tulemus.csv"
    $outputPath = Join-Path -Path $inputDir -ChildPath $outputFileName
}

# 3. Loe CSV-fail UTF-8 kodeeringus
$rawLines = [System.IO.File]::ReadAllLines($resolvedInput, [System.Text.Encoding]::UTF8)
if ($rawLines.Count -eq 0 -or [string]::IsNullOrWhiteSpace($rawLines[0])) {
    [Console]::Error.WriteLine("Viga: Sisendfail '$InputFile' on tühi.")
    exit 1
}

$headerColumns = $rawLines[0].Split(';') | ForEach-Object { $_.Trim() }
foreach ($requiredCol in @("Eesnimi", "Perenimi", "Isikukood")) {
    if ($headerColumns -notcontains $requiredCol) {
        [Console]::Error.WriteLine("Viga: Sisendfailist puudub nõutud veerg '$requiredCol'.")
        exit 1
    }
}

$rows = $rawLines | ConvertFrom-Csv -Delimiter ';'

$outputLines = [System.Collections.Generic.List[string]]::new()
$outputLines.Add("Isikukood;Nimi;Kasutajanimi;Sobiv")

$totalCount = 0
$warningCount = 0

if ($null -ne $rows) {
    foreach ($row in $rows) {
        $totalCount++

        $isikukood = if ($null -ne $row.Isikukood) { $row.Isikukood.Trim() } else { "" }
        $eesnimi   = if ($null -ne $row.Eesnimi)   { $row.Eesnimi.Trim() }   else { "" }
        $perenimi  = if ($null -ne $row.Perenimi)  { $row.Perenimi.Trim() }  else { "" }

        $nimi = ("$eesnimi $perenimi").Trim()
        $eesnimiClean = Format-UsernamePart -Text $eesnimi
        $perenimiClean = Format-UsernamePart -Text $perenimi
        $kasutajanimi = "$eesnimiClean.$perenimiClean"

        # Kontrolli kasutajanime pikkust (üle 20 märgi korral hoiatus)
        if ($kasutajanimi.Length -gt 20) {
            $sobiv = "Ei"
            $warningCount++
            Write-Warning "HOIATUS: Kasutajanimi '$kasutajanimi' ($($kasutajanimi.Length) märki) on pikem kui 20 märki – selle kasutajanimega kontot ei saaks teha."
        }
        else {
            $sobiv = "Jah"
        }

        $outputLines.Add("$isikukood;$nimi;$kasutajanimi;$sobiv")
    }
}

# 4. Kirjuta tulemus uude CSV-faili (UTF-8 ilma BOM-ita)
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllLines($outputPath, $outputLines, $utf8NoBom)

Write-Host "Töödeldi $totalCount kirjet (hoiatusi: $warningCount). Tulemus salvestati faili '$outputFileName'."
