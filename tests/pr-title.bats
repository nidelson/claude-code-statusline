load helper

check() { bash "$PROJECT_ROOT/.github/check-pr-title.sh" "$1"; }

@test "accepts conventional titles" {
  check "fix: vocabulário das dicas"
  check "perf(flow): a linha pronta volta a vir do cache"
  check "feat!: muda o contrato"
  check "chore(main): release 0.5.3"
}

@test "rejects titles release-please would ignore" {
  local title
  check "fix: contraprova"
  for title in "corrige a barra" "Fix: maiúscula" "fix:sem espaço" "fix: " \
    "fix : espaço antes" "fix(): escopo vazio" "wip: tipo que não existe" ""; do
    if check "$title" >/dev/null; then
      echo "aceitou: '$title'"
      return 1
    fi
  done
}

@test "the rejection says what to write" {
  run check "corrige a barra"
  [ "$status" -eq 1 ]
  [[ "$output" == *"corrige a barra"*"feat"*"fix"* ]]
}
