param(
  [string]$Tar = '',
  [switch]$Rollback,
  [string]$SshKey = "$env:USERPROFILE\.ssh\admin.pem",
  [string]$Server = 'root@47.122.123.62'
)

$ErrorActionPreference = 'Stop'

if ($Rollback) {
  Write-Host '[deploy] rollback to previous release'
  ssh -i $SshKey $Server "set -e; test -L /opt/libretv/app.prev; ln -sfn `$(readlink /opt/libretv/app.prev) /opt/libretv/app; pm2 restart libretv --update-env >/dev/null; sleep 4; curl -sf http://127.0.0.1:8080/api/status | head -c 160; echo; readlink -f /opt/libretv/app"
  if ($LASTEXITCODE -ne 0) { throw 'rollback failed' }
  exit 0
}

if (-not $Tar) {
  $latest = Get-ChildItem -Path (Join-Path $PSScriptRoot '..\dist') -Filter 'libretv-ui-*.tar.gz' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $latest) { throw 'no dist/libretv-ui-*.tar.gz found, run npm run pack:standalone first' }
  $Tar = $latest.FullName
}

if (-not (Test-Path $Tar)) { throw "tar not found: $Tar" }

$name = [System.IO.Path]::GetFileNameWithoutExtension([System.IO.Path]::GetFileNameWithoutExtension($Tar))
Write-Host "[deploy] upload $name"

scp -i $SshKey $Tar "${Server}:/tmp/$name.tar.gz"
if ($LASTEXITCODE -ne 0) { throw 'scp failed' }

$remote = @"
set -e
NAME='$name'
REL=/opt/libretv/releases/`$NAME
mkdir -p /opt/libretv/releases `$REL
tar -xzf /tmp/`$NAME.tar.gz -C `$REL
test -f `$REL/server.js
# first run: move legacy app dir into releases and mark it as previous
if [ -d /opt/libretv/app ] && [ ! -L /opt/libretv/app ]; then
  LEGACY=/opt/libretv/releases/legacy-2.24.0
  rm -rf `$LEGACY
  mv /opt/libretv/app `$LEGACY
  ln -sfn `$LEGACY /opt/libretv/app.prev
else
  ln -sfn "`$(readlink -f /opt/libretv/app)" /opt/libretv/app.prev
fi
ln -sfn `$REL /opt/libretv/app
pm2 restart libretv --update-env >/dev/null
sleep 5
echo '--- status ---'
curl -sf http://127.0.0.1:8080/api/status | head -c 200; echo
echo '--- current ---'
readlink -f /opt/libretv/app
echo '--- releases ---'
CUR=`$(readlink -f /opt/libretv/app)
PREV=`$(readlink -f /opt/libretv/app.prev 2>/dev/null || true)
i=0
for d in `$(ls -1dt /opt/libretv/releases/*); do
  [ "`$d" = "`$CUR" ] && continue
  [ "`$d" = "`$PREV" ] && continue
  i=`$((i+1))
  [ `$i -gt 3 ] && rm -rf "`$d"
done
ls -1 /opt/libretv/releases
"@

ssh -i $SshKey $Server $remote
if ($LASTEXITCODE -ne 0) { throw 'remote deploy failed, run scripts/deploy.ps1 -Rollback to restore' }

Write-Host '[deploy] verify public site'
curl.exe -s -o NUL -w 'https=%{http_code}`n' -m 20 https://tv.daidaiya.cn/
