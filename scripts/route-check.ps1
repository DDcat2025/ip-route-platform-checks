$ErrorActionPreference = "Continue"

$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ReportDir = Join-Path $RootDir "reports"
New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null
$Report = Join-Path $ReportDir ("route-check-{0}.md" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

$AiUrls = @(
  "https://api.openai.com",
  "https://chatgpt.com",
  "https://api.anthropic.com",
  "https://claude.ai",
  "https://www.anthropic.com",
  "https://gemini.google.com",
  "https://aistudio.google.com",
  "https://generativelanguage.googleapis.com",
  "https://api.mistral.ai",
  "https://api.x.ai",
  "https://openrouter.ai",
  "https://api.perplexity.ai"
)

$PlatformUrls = @(
  "https://www.google.com",
  "https://www.youtube.com",
  "https://github.com",
  "https://api.github.com",
  "https://x.com",
  "https://www.reddit.com",
  "https://discord.com",
  "https://web.telegram.org",
  "https://www.cloudflare.com",
  "https://www.apple.com",
  "https://www.microsoft.com",
  "https://www.amazon.com",
  "https://stripe.com",
  "https://vercel.com"
)

$Hosts = @(
  "chatgpt.com",
  "api.openai.com",
  "claude.ai",
  "api.anthropic.com",
  "gemini.google.com",
  "aistudio.google.com",
  "github.com",
  "api.github.com",
  "google.com",
  "youtube.com",
  "x.com",
  "reddit.com"
)

function Add-TextSection {
  param(
    [string]$Title,
    [scriptblock]$Body
  )
  Add-Content -Path $Report -Value ""
  Add-Content -Path $Report -Value "## $Title"
  Add-Content -Path $Report -Value ""
  Add-Content -Path $Report -Value '```text'
  & $Body | Out-String | Add-Content -Path $Report
  Add-Content -Path $Report -Value '```'
}

function Invoke-Curl {
  param([string[]]$Args)
  & curl.exe @Args 2>$null
}

function Get-HttpHead {
  param([string]$Url)
  Invoke-Curl @("-I", "-L", "-s", "--connect-timeout", "8", "--max-time", "20", $Url) | Select-Object -First 12
}

function Get-CfTrace {
  param([string]$Url)
  Invoke-Curl @("-L", "-s", "--connect-timeout", "8", "--max-time", "20", "$Url/cdn-cgi/trace") | Select-String -Pattern "^(ip|colo|loc|http|tls|warp)="
}

Set-Content -Path $Report -Value "# Route Check Report"
Add-Content -Path $Report -Value ""
Add-Content -Path $Report -Value ("- generated_at: {0}" -f (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ"))
Add-Content -Path $Report -Value ("- local_time: {0}" -f (Get-Date))
Add-Content -Path $Report -Value ("- machine: {0}" -f [System.Environment]::MachineName)

Add-TextSection "Public Egress IP" {
  Invoke-Curl @("-s", "--connect-timeout", "8", "--max-time", "20", "https://ipinfo.io/json")
  Invoke-Curl @("-s", "--connect-timeout", "8", "--max-time", "20", "https://ifconfig.me/all")
}

Add-TextSection "Cloudflare Trace" {
  Invoke-Curl @("-s", "--connect-timeout", "8", "--max-time", "20", "https://www.cloudflare.com/cdn-cgi/trace") | Select-String -Pattern "^(ip|colo|loc|http|tls|warp)="
}

Add-TextSection "AI Platform Trace And HTTPS" {
  foreach ($Url in $AiUrls) {
    "===== $Url ====="
    Get-CfTrace $Url
    Get-HttpHead $Url
    ""
  }
}

Add-TextSection "Common Platform HTTPS" {
  foreach ($Url in $PlatformUrls) {
    "===== $Url ====="
    Get-HttpHead $Url
    ""
  }
}

Add-TextSection "DNS Compare" {
  foreach ($HostName in $Hosts) {
    "===== $HostName ====="
    Resolve-DnsName $HostName -ErrorAction Continue | Format-Table -AutoSize | Out-String
  }
}

Add-TextSection "TLS And Network" {
  foreach ($HostName in "chatgpt.com", "api.openai.com", "claude.ai", "api.anthropic.com", "github.com", "google.com") {
    "===== $HostName ====="
    Test-NetConnection $HostName -Port 443 | Format-List | Out-String
  }
}

Add-TextSection "Local Proxy And Route" {
  "[proxy env]"
  Get-ChildItem Env:*proxy* | Format-Table -AutoSize | Out-String
  "[winhttp proxy]"
  netsh winhttp show proxy
  "[ipconfig]"
  ipconfig /all
  "[route]"
  route print
}

Write-Host "Report written to: $Report"
