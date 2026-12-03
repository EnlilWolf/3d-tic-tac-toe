param([string]$Model = "nvidia/nemotron-3.5-super-vl:free")
$key = $env:OPENROUTER_API_KEY
if (-not $key) { $key = Read-Host "Paste your OpenRouter API key" }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$prompt = "Write a complete single-file index.html: a 3D tic tac toe game (3x3x3) using Three.js loaded from a CDN with ES modules and an import map, no build step. Two players, drag to rotate, scroll or pinch to zoom, click or tap a cell to place X or O (a drag must not place a mark), show whose turn it is, detect all 49 winning lines, highlight the winner, handle a draw, and add a restart button. Keep the code compact. Reply with only the HTML in one code block."
$body = @{ model = $Model; stream = $true; max_tokens = 20000; messages = @(@{ role = "user"; content = $prompt }) } | ConvertTo-Json -Depth 5
$sb = New-Object Text.StringBuilder
$count = 0
Write-Host "Asking $Model ... dots mean it is working."
try {
  $req = [Net.HttpWebRequest]::Create("https://openrouter.ai/api/v1/chat/completions")
  $req.Method = "POST"
  $req.ContentType = "application/json"
  $req.Headers.Add("Authorization", "Bearer $key")
  $req.Timeout = 600000
  $req.ReadWriteTimeout = 300000
  $bytes = [Text.Encoding]::UTF8.GetBytes($body)
  $out = $req.GetRequestStream(); $out.Write($bytes, 0, $bytes.Length); $out.Close()
  $reader = New-Object IO.StreamReader($req.GetResponse().GetResponseStream(), [Text.Encoding]::UTF8)
  while ($null -ne ($line = $reader.ReadLine())) {
    if (-not $line.StartsWith("data: ")) { continue }
    $data = $line.Substring(6)
    if ($data -eq "[DONE]") { break }
    $j = $data | ConvertFrom-Json
    if ($j.error) { Write-Host "`nError: $($j.error.message)"; break }
    $piece = $j.choices[0].delta.content
    if ($piece) { [void]$sb.Append($piece) }
    $count++
    if ($count % 50 -eq 0) { Write-Host -NoNewline "." }
  }
  $reader.Close()
} catch { Write-Host "`nRequest failed: $($_.Exception.Message)" }
$m = [regex]::Match($sb.ToString(), "(?is)<!DOCTYPE html.*</html>")
if (-not $m.Success) { Write-Host "`nNo complete HTML received ($($sb.Length) characters). Run again or try another model."; return }
[IO.File]::WriteAllText((Join-Path (Get-Location) "index.html"), $m.Value)
Write-Host "`nSaved index.html ($($m.Value.Length) characters), built by $Model"