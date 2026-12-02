param(
	[string]$WorkingDirectory = '',
	[string]$HostName = '127.0.0.1',
	[int]$Port = 9876,
	[string]$ExecutablePath = 'target\release\filmcraft-cli.exe',
	[string]$LogFile,
	[Parameter(ValueFromPipeline = $true)]
	[string]$InputObject,
	[Parameter(ValueFromRemainingArguments = $true)]
	[string[]]$ProgramArguments
)

if ([string]::IsNullOrWhiteSpace($WorkingDirectory)) {
	if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
		$WorkingDirectory = Split-Path -Parent $PSScriptRoot
	} elseif (-not [string]::IsNullOrWhiteSpace($MyInvocation.MyCommand.Path)) {
		$WorkingDirectory = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
	} else {
		$WorkingDirectory = (Get-Location).Path
	}
}
Set-Location -LiteralPath $WorkingDirectory
$env:WGPU_BACKEND = "dx12"

$bridge = '{0}:{1}' -f $HostName, $Port
$commandPath = (Resolve-Path -LiteralPath $ExecutablePath -ErrorAction Stop).Path
$childArguments = @('mcp', '--bridge', $bridge) + @($ProgramArguments)

if ([string]::IsNullOrWhiteSpace($LogFile)) {
	if ($null -ne $InputObject) {
		$InputObject | & $commandPath @childArguments
	} else {
		& $commandPath @childArguments
	}
} else {
	if ($null -ne $InputObject) {
		$InputObject | & $commandPath @childArguments *> $LogFile
	} else {
		& $commandPath @childArguments *> $LogFile
	}
}