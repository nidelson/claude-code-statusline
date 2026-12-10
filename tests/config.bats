load helper

setup() {
  source "$PROJECT_ROOT/lib/core.sh"
  source "$PROJECT_ROOT/lib/config.sh"
  TMPCFG="$BATS_TEST_TMPDIR/config.json"
}

@test "falls back to defaults when the file is missing" {
  sl_config_load "$BATS_TEST_TMPDIR/does-not-exist.json"
  [ "$SL_CONFIG_WARN" = "" ]
  [ -n "$SL_CONFIG_LINES" ]
}

@test "reads lines and separator from the file" {
  cat > "$TMPCFG" <<'EOF'
{"version":1,"lines":[["model","git"],["rate-forecast"]],"separator":"."}
EOF
  sl_config_load "$TMPCFG"
  [ "$SL_CONFIG_SEP" = "." ]
  [ "$(printf '%s' "$SL_CONFIG_LINES" | sed -n 1p)" = "model git" ]
  [ "$(printf '%s' "$SL_CONFIG_LINES" | sed -n 2p)" = "rate-forecast" ]
}

@test "invalid JSON falls back to defaults and raises a warning" {
  printf 'this { is not json' > "$TMPCFG"
  sl_config_load "$TMPCFG"
  [ "$SL_CONFIG_WARN" = "config" ]
  [ -n "$SL_CONFIG_LINES" ]
}

@test "invalid JSON is never overwritten" {
  printf 'this { is not json' > "$TMPCFG"
  sl_config_load "$TMPCFG"
  [ "$(cat "$TMPCFG")" = 'this { is not json' ]
}

@test "reads a widget option" {
  cat > "$TMPCFG" <<'EOF'
{"version":1,"lines":[["rate-forecast"]],"widgets":{"rate-forecast":{"window":"5h"}}}
EOF
  sl_config_load "$TMPCFG"
  [ "$(sl_config_widget_opt rate-forecast window)" = "5h" ]
}

@test "icons default to enabled when unset" {
  cat > "$TMPCFG" <<'EOF'
{"version":1,"lines":[["model"]]}
EOF
  sl_config_load "$TMPCFG"
  [ "$SL_CONFIG_ICONS" = "1" ]
}

@test "icons can be disabled" {
  cat > "$TMPCFG" <<'EOF'
{"version":1,"lines":[["model"]],"icons":false}
EOF
  sl_config_load "$TMPCFG"
  [ "$SL_CONFIG_ICONS" = "0" ]
}

@test "icons default to enabled when the file is missing" {
  sl_config_load "$BATS_TEST_TMPDIR/does-not-exist.json"
  [ "$SL_CONFIG_ICONS" = "1" ]
}

@test "missing widget option returns empty" {
  cat > "$TMPCFG" <<'EOF'
{"version":1,"lines":[["model"]]}
EOF
  sl_config_load "$TMPCFG"
  [ -z "$(sl_config_widget_opt model color)" ]
}

@test "a false widget option survives as false" {
  # Em jq, `//` cai para o lado direito em null E em false. Com `// empty` uma
  # opção booleana desligada voltaria vazia, e seria lida como "não configurado".
  cat > "$BATS_TEST_TMPDIR/config.json" <<'JSON'
{"version":1,"lines":[["model"]],"widgets":{"context":{"tokens":false}}}
JSON
  sl_config_load "$BATS_TEST_TMPDIR/config.json"
  [ "$(sl_config_widget_opt context tokens)" = "false" ]
}

@test "a true widget option comes back as true" {
  cat > "$BATS_TEST_TMPDIR/config.json" <<'JSON'
{"version":1,"lines":[["model"]],"widgets":{"context":{"tokens":true}}}
JSON
  sl_config_load "$BATS_TEST_TMPDIR/config.json"
  [ "$(sl_config_widget_opt context tokens)" = "true" ]
}

@test "a numeric widget option comes back as a string" {
  cat > "$BATS_TEST_TMPDIR/config.json" <<'JSON'
{"version":1,"lines":[["git"]],"widgets":{"git":{"ttl":30}}}
JSON
  sl_config_load "$BATS_TEST_TMPDIR/config.json"
  [ "$(sl_config_widget_opt git ttl)" = "30" ]
}

@test "an unset widget option comes back empty" {
  cat > "$BATS_TEST_TMPDIR/config.json" <<'JSON'
{"version":1,"lines":[["git"]]}
JSON
  sl_config_load "$BATS_TEST_TMPDIR/config.json"
  [ "$(sl_config_widget_opt git ttl)" = "" ]
}

@test "an absent option falls back to the given default" {
  cat > "$BATS_TEST_TMPDIR/config.json" <<'JSON'
{"version":1,"lines":[["cache"]]}
JSON
  sl_config_load "$BATS_TEST_TMPDIR/config.json"
  [ "$(sl_config_widget_opt cache label "cache:")" = "cache:" ]
}

@test "an explicitly empty option beats the default" {
  # bash não distingue "ausente" de "presente e vazio" — as duas chegariam
  # como "". Quem decide é o teste contra null, dentro do jq.
  cat > "$BATS_TEST_TMPDIR/config.json" <<'JSON'
{"version":1,"lines":[["cache"]],"widgets":{"cache":{"label":""}}}
JSON
  sl_config_load "$BATS_TEST_TMPDIR/config.json"
  [ "$(sl_config_widget_opt cache label "cache:")" = "" ]
}

@test "the default applies with no config file at all" {
  sl_config_load "$BATS_TEST_TMPDIR/absent.json"
  [ "$(sl_config_widget_opt cache label "cache:")" = "cache:" ]
}

@test "an option on a command instance survives the name mangling" {
  # `command:<nome>` traz dois-pontos, e o nome da instância pode trazer
  # underscore. Os dois precisam atravessar a virada para nome de variável.
  cat > "$TMPCFG" <<'JSON'
{"version":1,"lines":[["command:my_build"]],"widgets":{"command:my_build":{"cmd":"echo hi"}}}
JSON
  sl_config_load "$TMPCFG"
  [ "$(sl_config_widget_opt command:my_build cmd)" = "echo hi" ]
}

@test "widget names that differ only by hyphen and underscore do not collide" {
  # Trocar hífen por underscore no nome da variável, como faz _sl_slug em
  # lib/core.sh, faria `a-b` e `a_b` apontarem para a mesma variável.
  cat > "$TMPCFG" <<'JSON'
{"version":1,"lines":[["a-b"]],"widgets":{"a-b":{"label":"hifen"},"a_b":{"label":"underscore"}}}
JSON
  sl_config_load "$TMPCFG"
  [ "$(sl_config_widget_opt a_b label)" = "underscore" ]
  [ "$(sl_config_widget_opt a-b label)" = "hifen" ]
}

@test "a key that is not a valid variable name falls back to the default" {
  # Chave com ponto não forma nome de variável, e é descartada no parse.
  #
  # `label[0]` é o caso que de fato morde: para o bash, colchetes num nome são
  # índice de array, e um escalar responde ao índice 0. Sem o filtro, quem
  # pedisse `label[0]` receberia o valor de `label` — uma opção que não pediu.
  cat > "$TMPCFG" <<'JSON'
{"version":1,"lines":[["cache"]],"widgets":{"cache":{"label":"real","bad.key":"x"}}}
JSON
  sl_config_load "$TMPCFG"
  [ "$(sl_config_widget_opt cache label)" = "real" ]
  [ "$(sl_config_widget_opt cache bad.key "padrao")" = "padrao" ]
  [ "$(sl_config_widget_opt cache "label[0]" "padrao")" = "padrao" ]
}

@test "reloading a config forgets options from the previous one" {
  # As opções agora moram em variáveis, que sobrevivem ao segundo load. Sem
  # limpeza, uma opção removida do arquivo continuaria valendo.
  cat > "$TMPCFG" <<'JSON'
{"version":1,"lines":[["cache"]],"widgets":{"cache":{"label":"antigo"}}}
JSON
  sl_config_load "$TMPCFG"
  [ "$(sl_config_widget_opt cache label "padrao")" = "antigo" ]
  cat > "$TMPCFG" <<'JSON'
{"version":1,"lines":[["cache"]]}
JSON
  sl_config_load "$TMPCFG"
  [ "$(sl_config_widget_opt cache label "padrao")" = "padrao" ]
}

@test "the setup default matches the built-in default" {
  local block="$BATS_TEST_TMPDIR/setup.json" builtin
  sl_config_load "$BATS_TEST_TMPDIR/does-not-exist.json"
  builtin="$SL_CONFIG_LINES/$SL_CONFIG_SEP/$SL_CONFIG_ICONS"

  # O bloco ```json do Passo 5, sem as cercas.
  awk '/^## /{step=/^## Passo 5:/} /^```/{inside=0} step&&inside; /^```json/{inside=1}' \
    "$PROJECT_ROOT/commands/setup.md" > "$block"
  # Contraprova: um bloco ausente ou ilegível cairia no próprio default, e a
  # comparação abaixo passaria comparando o default consigo mesmo.
  if ! jq -e .lines "$block" >/dev/null 2>&1; then
    echo "Não achei um JSON válido sob o título '## Passo 5:' de commands/setup.md."
    echo "Se o passo mudou de nome ou de número, ajuste este teste."
    return 1
  fi
  sl_config_load "$block"
  if [ -n "$SL_CONFIG_WARN" ]; then
    echo "O JSON do Passo 5 de commands/setup.md não é uma configuração válida:"
    echo "'lines' tem de ser uma lista de listas de nomes de widget."
    return 1
  fi

  if [ "$SL_CONFIG_LINES/$SL_CONFIG_SEP/$SL_CONFIG_ICONS" != "$builtin" ]; then
    echo "SL_CONFIG_DEFAULT_* em lib/config.sh e o JSON do Passo 5 de"
    echo "commands/setup.md têm de ser o mesmo default. Mude os dois juntos."
    diff <(printf '%s\n' "$builtin") \
         <(printf '%s\n' "$SL_CONFIG_LINES/$SL_CONFIG_SEP/$SL_CONFIG_ICONS")
    return 1
  fi
}
