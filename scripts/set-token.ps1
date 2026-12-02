param(
	[switch]$Persist
)

$randomNumberGenerator = [Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $tokenBytes = New-Object byte[] 32
    $randomNumberGenerator.GetBytes($tokenBytes)
    $env:FILMCRAFT_CONTROL_TOKEN = [BitConverter]::ToString($tokenBytes).Replace("-", "").ToLowerInvariant()

	if ($Persist) {
		[Environment]::SetEnvironmentVariable(
			"FILMCRAFT_CONTROL_TOKEN",
			$env:FILMCRAFT_CONTROL_TOKEN,
			[EnvironmentVariableTarget]::User
		)
	}
}
finally {
    $randomNumberGenerator.Dispose()
}