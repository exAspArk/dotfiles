# Standard #############################################################################################################

alias c="cat"
ccopy() {
  cat $1 | tee >(pbcopy)
}
alias l="ls -alh"
alias mkdir="mkdir -p"
alias perm='stat -f "%OLp"'
alias m='make'
alias tl='tail'
alias tf='tail -f'
alias ports='lsof -i -n -P'
port() {
  lsof -i :$1
}
rport() {
  nc -zv $1 $2
}
rport6() {
  nc -zv6 $1 $2
}
alias ns='scutil --dns | grep nameserver | sort -u'
alias ':q'='exit'
alias pbc='pbcopy'
alias pbp='pbpaste'
alias hist="history | awk '{a[\$2]++}END{for(i in a){print a[i] \" \" i}}' | sort -rn | head"
alias tree="find . -print | sed -e 's;[^/]*/;|__;g;s;__|; |;g'"
b64() {
  echo $1 | base64 --decode
}

alias t='trash'
av() {
  java -jar ~/.config/avro-tools.jar tojson $1 | jq . | tee >(pbcopy)
}
avs() {
  java -jar ~/.config/avro-tools.jar getschema $1 | tee >(pbcopy)
}

alias sl='screen -ls'
alias sa='screen -r' # attach by name
sc() {               # create screen session
  if [ -z "$1" ]; then
    session_name=$(date +%s)
  else
    session_name=$1
  fi

  # Set vi mode (Ctrl+A and Esc to enter command mode to scroll) and load sshrc
  screen -dmS "$session_name" bash -c "set -o vi; clear; echo 'Screen session created: $session_name'; exec bash --init-file $SSHHOME/.sshrc"
  sa $session_name
}

# Nix ##################################################################################################################

alias ninstall='sudo -H darwin-rebuild switch --show-trace'
alias nupgrade='sudo -H nix-channel --update'
alias nsearch='nix-env -qaP'
nuninstall() {
  if (( $# > 0 )); then
    nix-env --uninstall "$@" || return
  fi
  # Delete all old generations, removing their rollback history.
  sudo -H nix-collect-garbage -d
}

# SSH ##################################################################################################################

alias s="sshrc"

# Vim ##################################################################################################################

if command -v nvim &> /dev/null; then
  alias v='nvim'
else
  alias v='vim'
fi

# Ruby #################################################################################################################

alias be='bundle exec'
alias bo="bundle open"
alias b='bundle'
alias srs='bundle exec spring rails s'
alias ss='bundle exec spring stop'
sr() {
  if bundle exec spring &> /dev/null; then
    bundle exec spring rspec $@
  else
    bundle exec rspec $@
  fi
}
srk() {
  if bundle exec spring &> /dev/null; then
    bundle exec spring rake $@
  else
    bundle exec rake $@
  fi
}
src() {
  if bundle exec spring &> /dev/null; then
    bundle exec spring rails c $@
  else
    bundle exec rails c $@
  fi
}

# JS ###################################################################################################################

alias p='pnpm'
alias y='yarn'

# Elixir ###############################################################################################################
#
alias mi='iex -S mix'

# Kubernetes ###########################################################################################################

alias k='kubectl'
alias kg='kubectl get'
alias kgp='kubectl get pods'
kgpw() { # kgpw [pod pattern]
  if [ -z "$1" ]; then
    watch -n 1 "kubectl get pod"
  else
    watch -n 1 "kubectl get pod | grep $1"
  fi
}
ktpw() { # ktpw [pod pattern]
  if [ -z "$1" ]; then
    watch -n 1 "kubectl top pod"
  else
    watch -n 1 "kubectl top pod | grep $1"
  fi
}
alias kgpa='kubectl get pods -A'
alias kgn='kubectl get nodes -o custom-columns=NODE:.metadata.name,"NODE GROUP:.metadata.labels.eks\.amazonaws\.com/nodegroup",ARCH:.status.nodeInfo.architecture | sort -s -k 2'
kgnp() { # kgnp [node-pattern]
  if [ -z "$1" ]; then
    kubectl get pod -o custom-columns=NODE:.spec.nodeName,NAME:.metadata.name --all-namespaces | sort
  else
    kubectl get pod -o custom-columns=NODE:.spec.nodeName,NAME:.metadata.name --all-namespaces | grep $1
  fi
}
alias kgi='kubectl get ingress'
alias kgia='kubectl get ingress -A'
kgiw() {
  watch -n 1 "kubectl get ingress $@"
}
alias kd='kubectl describe'
alias kdp='kubectl describe pod'
alias kdel='kubectl delete'
kdela () { # kdela [resource] [pattern]
  kubectl get "$1" | grep -E "$2" | awk '{print $1}' | xargs -r -I % sh -c 'echo "$1" && kubectl delete "$2" "$1"' _ % "$1"

}
alias ke='kubectl edit'
alias ked='kubectl edit deployment'
kex() {
  if kubectl get pod "$1" >/dev/null 2>&1; then
    kubectl exec -it $1 "${@:2}" -- bash
  else
    kubectl exec -it deployment/$1 "${@:2}" -- bash
  fi
}
kexsh() {
  kubectl exec -it $1 "${@:2}" -- sh
}
klf() {
  kubectl logs -f "pod/$1" "${@:2}" 2>/dev/null ||
    kubectl logs -f "deployment/$1" --all-containers=true "${@:2}"
}
klft() {
  kubectl logs -f --tail=100 $1 "${@:2}"
}
klfa() {
  stern $1 -l app.kubernetes.io/name=$1 --init-containers false -t=short --template '{{printf "%s %s\n" .PodName .Message}}' ${@:2}
}
alias kaf='kubectl apply -f' # file
alias kak='kubectl apply -k' # kustomization path
alias kl='kubectl logs'
alias kt='kubectl top'
alias ktp='kubectl top pods'
ktn() { # prints nodes with their node groups
  header=""
  kubectl top nodes | while IFS= read -r line; do
    if [[ ! $header ]]; then
      header="$line NODE-GROUP"
      echo "$header"
      continue
    fi
    name=$(echo $line | awk '{print $1}')
    node_group=$(kg node $name -o custom-columns="NODE GROUP:.metadata.labels.eks\.amazonaws\.com/nodegroup" | tail +2)
    echo "$line $node_group"
  done | {
    read -r header # read the header line
    echo "$header"
    sort -k$(echo "$header" | wc -w) # sort by last column (node group)
  }
}
alias kp='kubectl port-forward'
alias kr='kubectl rollout restart deployment'
kra() { # kra [pattern]
  kubectl get deployment | grep $1 | awk '{print $1}' | xargs -I % echo "sleep 2 && echo % && kubectl rollout restart deployment %" | sh
}
alias kk='kubectl kustomize'
alias kga="kubectl get \$(kubectl api-resources --namespaced=true --no-headers -o name | egrep -v 'events|nodes' | paste -s -d, - ) --no-headers"
kn() { # kn namespace-name
  if [ -z "$1" ]; then
    kubectl get namespaces
    echo ""
    kubectl config view --minify -o jsonpath='{..namespace}'
  else
    kubectl config set-context --current --namespace=$1
  fi
}
kc() { # kc context-name
  if [ -z "$1" ]; then
    kubectl config get-contexts
  else
    kubectl config use-context $1
  fi
}
ksealed() {
  kubectl get secret $1 -o json | jq '.data | map_values(@base64d)'
}
kseal() { # kseal my-secret KEY1=val1 KEY2=val2 or kseal my-secret.yaml [KEY1=val1 ...]
  secret_name="$1"
  shift

  if [[ $secret_name == *.yaml ]]; then
    if [[ $# -eq 0 ]]; then
      kubeseal --format yaml < "$secret_name" > "$secret_name.tmp" && mv "$secret_name.tmp" "$secret_name"
      return
    fi

    name="$(kubectl get -f "$secret_name" -o jsonpath='{.metadata.name}')"
    keyvals=()
    for keyval in "$@"; do keyvals+=(--from-literal="$keyval"); done

    kubectl create secret generic "$name" --dry-run=client "${keyvals[@]}" -o yaml | kubeseal --format yaml --merge-into "$secret_name"
    return
  fi

  keyvals=()
  for keyval in "$@"; do keyvals+=(--from-literal="$keyval"); done

  if [[ -f sealed-secret.yaml ]]; then
    kubectl create secret generic "$secret_name" --dry-run=client "${keyvals[@]}" -o yaml | kubeseal --format yaml --merge-into sealed-secret.yaml
  else
    kubectl create secret generic "$secret_name" --dry-run=client "${keyvals[@]}" -o yaml | kubeseal --format yaml > sealed-secret.yaml
  fi
}

# Git ##################################################################################################################

if [ -n "$ZSH_VERSION" ]; then alias git='nocorrect git'; fi
alias g='git'
alias ga='git add'
alias gap='git add -p'
alias gai='git add -i'
alias gaa='git add --all'
alias gb='git branch'
alias gbc='git branch --show-current && git branch --show-current | pbcopy' # copy current branch name
alias gbd='git branch -d'
alias gbD='git branch -D'
alias gbs='git branch --sort=-committerdate'
alias gbm='git branch --merged'
alias gbt='git branch --set-upstream-to=origin/$(git rev-parse --abbrev-ref HEAD) $(git rev-parse --abbrev-ref HEAD)'
alias gc='git commit -v --allow-empty'
alias gc!='git commit -v --amend'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gcm='git checkout master 2> /dev/null || git checkout main'
alias gcd='git checkout develop'
alias gcs='git checkout staging'
alias gcp='git cherry-pick'
alias gd='git diff HEAD'
alias gdw='git diff HEAD --color-words'
alias gdf='git diff --name-status HEAD'
alias gds='git diff --staged'
alias gbl='git blame'
alias gf='git fetch --all'
alias gl='git pull'
alias glr='git pull --rebase'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpt='git push --tags'
alias gpu='git push -u origin'
alias gt='git tag'
alias gm='git merge --no-ff'
alias gmu='git merge upstream/$(git_current_branch)'
alias gr='git remote'
alias gra='git remote add'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbs='git rebase --skip'
alias grbi='git rebase -i'
alias gst='git status'
alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit --no-verify -m "WIP"'
glog() {
  local LAST_COMMIT_TIME="$(git log -1 --pretty=format:%cd)"
  local FORMAT=''
  FORMAT+='%C(bold blue)%h%C(reset) '    # abbreviated commit hash
  FORMAT+='%C(bold yellow)%d%C(reset) '  # ref name
  FORMAT+='%C(black)%s%C(reset) '        # commit message
  FORMAT+='%C(dim black)– %an%C(reset) ' # author name
  FORMAT+='%C(dim yellow)(%ad)'          # author date custom

  git log \
    --graph \
    --branches \
    --remotes \
    --tags \
    --topo-order \
    --before="$LAST_COMMIT_TIME" \
    --format=format:"$FORMAT" \
    --date=iso
}
gdm() {
  git diff $1^..$1
}
alias gclog="git log --no-merges --pretty=format:'%s (%an)'"
alias ggrep="git log --grep"
alias grs='git reset'
alias grsh='git reset --hard'
alias grss='git reset --soft HEAD~'
alias gres='git restore'
alias gress='git restore --staged'
greS() {
  git restore --staged $1 && git restore $1
}
alias grv='git revert'
alias gsh='git stash'
alias gshp='git stash pop'
alias gcl='git reset --hard HEAD'
alias gs='git show --color-words'
alias gsc='git rev-parse HEAD && git rev-parse HEAD | pbcopy' # copy current commit SHA
# commit count
alias gstats='git shortlog -sn --no-merges'
# lines count
alias glstats='git ls-files -z | xargs -0n1 git blame -w --line-porcelain | grep -a "^author " | sort -f | uniq -c | sort -n -r'
# gdiff <file1> <file2>
alias gdiff='git diff --color-words --no-index'
alias lg='lazygit'

# Terraform ############################################################################################################

alias ti='terraform init'
alias tp='terraform plan'
alias ta='terraform apply -auto-approve'
alias to='terraform output -json'

# GitHub ###############################################################################################################

alias ghp='gh pr view --web'
alias ghr='gh repo view --web'
# ghc [COMMIT SHA]
ghc() { # Open a specific commit
  local REPO_PATH=$(git remote -v | grep 'origin.*fetch' | sed -e 's/.*github.com:\(.*\)\.git (fetch)/\1/')
  open "https://github.com/${REPO_PATH}/commit/$1"
}
ghcl() { # Open last commit
  local REPO_PATH=$(git remote -v | grep 'origin.*fetch' | sed -e 's/.*github.com:\(.*\)\.git (fetch)/\1/')
  local LAST_COMMIT_SHA=$(git rev-parse HEAD)
  open "https://github.com/${REPO_PATH}/commit/$LAST_COMMIT_SHA"
}
# ghl [FILE PATH]:[LINE]
ghl() {
  local REPO_PATH=$(git remote -v | grep 'origin.*fetch' | sed -e 's/.*github.com:\(.*\)\.git (fetch)/\1/')
  local MAIN_BRANCH=$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)
  local LINE_PATH=$(echo $1 | sed 's/:/#L/')
  open "https://github.com/${REPO_PATH}/blob/${MAIN_BRANCH}/${LINE_PATH}"
}
# ghf [FILE PATH]
ghf() {
  local REPO_PATH=$(git remote -v | grep 'origin.*fetch' | sed -e 's/.*github.com:\(.*\)\.git (fetch)/\1/')
  local MAIN_BRANCH=$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)
  local FILE_PATH=$1
  open "https://github.com/${REPO_PATH}/blob/${MAIN_BRANCH}/${FILE_PATH}"
}
# ghb [FILE PATH]:[LINE]
ghb() {
  local REPO_PATH=$(git remote -v | grep 'origin.*fetch' | sed -e 's/.*github.com:\(.*\)\.git (fetch)/\1/')
  local MAIN_BRANCH=$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)
  local LINE_PATH=$(echo $1 | sed 's/:/#L/')
  open "https://github.com/${REPO_PATH}/blame/${MAIN_BRANCH}/${LINE_PATH}"
}
alias copilot='copilot --allow-all-tools'

# Ffmpeg ###############################################################################################################

# vcompress video.mp4 1280:720
vcompress() {
  if [[ $# -eq 1 ]]; then
    local file
    if [[ -n ${ZSH_VERSION:-} ]]; then setopt localoptions nonomatch; fi
    for file in *.mp4; do
      [[ -f "$file" ]] || continue
      [[ "$file" == *-compressed.mp4 ]] && continue
      ffmpeg -n -i "$file" -vcodec libx264 -crf 24 -vf "scale=$1" "${file%.mp4}-compressed.mp4"
    done
  else
    ffmpeg -n -i "$1" -vcodec libx264 -crf 24 -vf "scale=$2" "${1%.mp4}-compressed.mp4"
  fi
}
# vspeedup video.mp4 1.10
vspeedup () {
  ffmpeg -i $1 -vf "setpts=(PTS-STARTPTS)/$2" -af atempo=$2 "output-${2}x.mp4"
}
# vconcat
vconcat() {
  local f
  if [[ -n ${ZSH_VERSION:-} ]]; then setopt localoptions nonomatch; fi
  for f in *; do
    [[ -f "$f" ]] || continue
    case "$f" in *.mov|*.mp4) printf "file '%s'\n" "$f";; esac
  done > _concat-list.txt
  ffmpeg -f concat -safe 0 -i _concat-list.txt -c copy out.mp4 && rm _concat-list.txt
}
# vmp4 input.webm (convert to mp4)
vmp4() {
  ffmpeg -fflags +genpts -i $1 -r 24 $1.mp4
}
# vmp3 input.mkv (convert to mp3)
vmp3() {
  filename_without_ext="${1%.*}"
  # ignore video stream, use libmp3lame codec, set bitrate to 128k
  ffmpeg -i $1 -vn -acodec libmp3lame -b:a 128k "${filename_without_ext}.mp3"
}
# vmp3chunk input.mkv [15](optional) (convert to smallest mp3 chunks of 15 minutes)
vmp3chunk() {
  if [ -z "$2" ]; then
    segment_time=20 # default segment time in minutes
  else
    segment_time=$2
  fi
  filename_without_ext="${1%.*}"
  # ignore video stream, use libmp3lame codec, downmix to mono, set bitrate to 32k, split into segments of N minutes
  ffmpeg -i $1 -vn -acodec libmp3lame -ac 1 -ar 22050 -b:a 32k -f segment -segment_time $(echo "$segment_time * 60" | bc) -reset_timestamps 1 -segment_format mp3 "${filename_without_ext}_%01d.mp3"
}

alias trs='transmission-remote localhost:9091 -t all --sequential-download'
