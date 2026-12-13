# Use it with DNG files (https://helpx.adobe.com/camera-raw/using/adobe-dng-converter.html)
# and EXIFTOOL (https://exiftool.org/)

function Get-ExifData {
  [CmdletBinding()]
  param (
    [Parameter(Mandatory, Position = 0, ValueFromPipeline, ValueFromPipelineByPropertyName)]
    [Alias("FullName")]
    [string]$Image
  )
begin{
	$exifObject = exiftool.exe -json $Image | ConvertFrom-Json
	$exifObject
	}
 
}

$excludeExtensions = @(".dng", ".jpg", "jxl", ".png", ".mov", ".ps1", ".psm1")  # Extensions to skip
$AnamorphLenses = @("SIRUI 20/F1.8 M43|SIRUI 40/F1.8 M43") #add Lenses separated by "|" within double quotes (e.g. "Lens1|Lens2|...|LensXX")
$files = Get-ChildItem $Scriptroot -File | ?{$excludeExtensions -notcontains $_.Extension.ToLower()}
$dngconverter = "C:\Program Files\Adobe\Adobe DNG Converter\Adobe DNG Converter.exe"
$exiftool ="$($env:LOCALAPPDATA)\Microsoft\WindowsApps\exiftool.exe"

#check if Adobe DNG Converter is installed
if (!(Get-Item $dngconverter)){
    $DNGconverterDownloadURL = 'https://www.adobe.com/go/dng_converter_win'
    $DNGconverterFinalDownloadURL = [System.Net.HttpWebRequest]::Create($DNGconverterDownloadURL).GetResponse().ResponseUri.AbsoluteUri
    $DNGconverterDownloadFilename = $DNGconverterFinalDownloadURL.split("/")[-1]
    $InstallerOutputfile = "$PSScriptRoot\$DNGconverterDownloadFilename"
    Start-BitsTransfer -Source $DNGconverterFinalDownloadURL -Destination $InstallerOutputfile -Priority High -TransferPolicy Always -ErrorAction Continue -ErrorVariable $ErrorBits
    Start-Process -FilePath $InstallerOutputfile -ArgumentList "/VERYSILENT /NORESTART" -Wait
    Remove-Item -Path $InstallerOutputfile -Force
    }

#check if EXIFTOOL is installed
if (!(Get-Item $exiftool)){
    $exiftoolDownloadURL = 'https://sourceforge.net/projects/exiftool/files/latest/download'
    $exiftoolFinalDownloadURL = [System.Net.HttpWebRequest]::Create($exiftoolDownloadURL).GetResponse().ResponseUri.AbsoluteUri
    $exiftoolDownloadFilename0 = $exiftoolFinalDownloadURL.split("/")[-1]
    $exiftoolDownloadFilename = $exiftoolDownloadFilename0.split("?")[0]
    $exiftoolDownloadFilenameWithoutExtension = $exiftoolDownloadFilename.SubString(0, $exiftoolDownloadFilename.LastIndexOf('.'))
    $InstallerOutputfile = "$PSScriptRoot\$exiftoolDownloadFilename"
    Start-BitsTransfer -Source $exiftoolFinalDownloadURL -Destination $InstallerOutputfile -Priority High -TransferPolicy Always -ErrorAction Continue -ErrorVariable $ErrorBits
    Expand-Archive -LiteralPath $InstallerOutputfile -DestinationPath "$PSScriptRoot\"
    Rename-Item -Path "$PSScriptRoot\$exiftoolDownloadFilenameWithoutExtension\exiftool(-k).exe" -NewName "$PSScriptRoot\$exiftoolDownloadFilenameWithoutExtension\exiftool.exe" -ErrorAction 0
    Remove-Item -Path "$PSScriptRoot\$exiftoolDownloadFilenameWithoutExtension\README.txt" -ErrorAction 0
    Copy-Item -Path "$PSScriptRoot\$exiftoolDownloadFilenameWithoutExtension\*" -Destination "$($env:LOCALAPPDATA)\Microsoft\WindowsApps\*" -Recurse -Force -ErrorAction 0
    Remove-Item -Path "$PSScriptRoot\$exiftoolDownloadFilenameWithoutExtension" -Recurse -Force
    Remove-Item -Path $InstallerOutputfile -Force
    }

#Process files and convert to dng
foreach ($file in $files.FullName){
     if (Get-ExifData $file | ?{$_.LensID -match $AnamorphLenses}){
# Adobe DNG Converter CLI syntax:
# "Adobe DNG Converter.exe" [options] inputFolder outputFolder
     $ArgumentList = @("-c -p1 -cr7.1 -dng1.7.1 ""$file""")
     Start-Process -FilePath $dngconverter -ArgumentList $ArgumentList -Wait
     Write-Host "Convert $file"
     Move-Item -Path $file -Destination ([System.IO.Directory]::CreateDirectory($pwd.path + '\Anamorph_Cam-RAW'))
     Write-Host "Move $file to $PWD\Anamorph_Cam-RAW\"
    }
}

#Process dng-files and modify with exiftool
foreach ($dng in Get-Childitem -Path $ScriptRoot | ?{".dng" -contains $_.Extension.ToLower()}){
    if (Get-ExifData $dng | ?{$_.LensID -match $AnamorphLenses}){
    Start-Process -FilePath "exiftool.exe" -ArgumentList "-DefaultScale=""1.33 1.0"" -overwrite_original ""$dng"""
    Write-Host "Add DefaultScale=""1.33 1.0"" to ""$dng"""
    }
}