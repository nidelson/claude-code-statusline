load ../helper

# Teto de processos por repaint.
#
# O Claude Code cancela a statusline que ainda está rodando quando chega um
# evento novo, e onde criar processo é caro — EDR interceptando cada um — a
# barra some durante trabalho ativo. Já aconteceu: o repaint gastava 116
# execuções externas. O histórico está no cabeçalho de lib/config.sh.
#
# Conta execuções de programa externo. Um `$( )` sem programa dentro também é
# fork e não aparece aqui, nem um programa chamado por caminho absoluto: os
# dois continuam sendo coisa para a revisão pegar. Também ficam de fora o
# bin/launcher.sh e os widgets `git`, `command` e `worktree`.
#
# Fica fora de tests/*.bats porque o CI do Windows roda só aquele nível, e lá o
# jq ganha um `tr` por chamada (lib/core.sh) — a contagem é outra.

# Medido em 10/12/2026: 74 no macOS, 76 no Linux, onde as sondas de `stat` e
# `date` só acertam na segunda forma.
#
# O piso serve a duas coisas: um ganho de verdade baixa o teto junto, e um
# repaint que escape dos substitutos abaixo não passa por econômico.
REPAINT_MAX_EXECS=76
REPAINT_MIN_EXECS=71

# Tudo o que bin/, lib/ e widgets/ chamam num repaint. O PATH medido tem um
# substituto que registra e executa cada um destes; qualquer outro programa da
# máquina vira um substituto que registra e falha.
COUNTED="awk basename bash cat chmod cksum cut date dirname git grep head jq mkdir mv rm sed sort stat tail tr wc"

setup() {
  unset SL_FORECAST_BIN SL_SPRINT_BIN SL_NOW CLAUDE_RATE_NOW
  unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
  T="$BATS_TEST_TMPDIR"
  export HOME="$T/home" XDG_CONFIG_HOME="$T/config" XDG_CACHE_HOME="$T/xdg"
  export SL_CACHE_DIR="$T/cache" CLAUDE_RATE_STATE_DIR="$T/rate"
  export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
  mkdir -p "$T/shims" "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME/claude-code-statusline"
  make_shims
  make_fixture
}

make_shims() {
  local cmd real
  # Só builtins neste laço: são milhares de nomes, e um processo por nome
  # levaria segundos.
  while IFS= read -r cmd; do
    case "$cmd" in */*|.|..) continue ;; esac
    printf '#!/bin/sh\necho "${0##*/}" >> "%s"\nexit 127\n' "$T/uncounted.log" > "$T/shims/$cmd"
  done < <(compgen -c)

  for cmd in $COUNTED; do
    real="$(command -v "$cmd")"
    printf '#!/bin/sh\necho %s >> "%s"\nexec "%s" "$@"\n' "$cmd" "$T/execs.log" "$real" > "$T/shims/$cmd"
  done

  # O relógio é do teste, mas a chamada conta: exportar SL_NOW esconderia todo
  # `date +%s` que voltasse ao repaint.
  real="$(command -v date)"
  printf '#!/bin/sh\necho date >> "%s"\nif [ "$*" = +%%s ]; then read -r now < "%s"; echo "$now"; exit; fi\nexec "%s" "$@"\n' \
    "$T/execs.log" "$T/now" "$real" > "$T/shims/date"
  chmod +x "$T/shims"/*
}

# A barra padrão do /setup, com cada widget tendo o que dizer. `refresh: false`
# porque a busca do flow roda em segundo plano e não faz parte do repaint.
make_fixture() {
  cat > "$XDG_CONFIG_HOME/claude-code-statusline/config.json" <<'JSON'
{"version":1,
 "lines":[["repo","branch","git-status","worktree","velocity","cache","cost","flow","model"],
          ["context","rate-forecast","sprint"],["tip"]],
 "widgets":{"cost":{"warn":5,"crit":15},"flow":{"refresh":false}}}
JSON

  REPO="$T/repo"
  git init -q -b main "$REPO"
  git -C "$REPO" -c user.name=t -c user.email=t@t commit -q --allow-empty -m x
  mkdir -p "$REPO/_bmad-output/implementation-artifacts"
  printf 'development_status:\n  epic-1: in-progress\n  1-1-a: done\n  1-2-b: review\n' \
    > "$REPO/_bmad-output/implementation-artifacts/sprint-status.yaml"

  printf '%s' '{"ok":true,"budget":{"percentage":25.4,"projected_percentage":116.2,"renewal_epoch":1800600000,"blocked_epoch":1800200000,"consumed_usd":10},"requests":{"percentage":12.1,"unlimited":false}}' \
    > "$XDG_CACHE_HOME/flow-consumption.json"
  # Busca antiga: no empate de mtime com a linha pronta, o flow a refaz.
  touch -t 202001010000 "$XDG_CACHE_HOME/flow-consumption.json"

  printf '%s\n' '{"type":"assistant","promptId":"p1","timestamp":"2027-01-15T05:10:00Z","message":{"usage":{"input_tokens":10,"cache_read_input_tokens":100,"cache_creation_input_tokens":50,"output_tokens":20,"cache_creation":{"ephemeral_1h_input_tokens":50}}}}' \
    > "$T/transcript.jsonl"

  jq --arg cwd "$REPO" --arg tr "$T/transcript.jsonl" \
    '.workspace.current_dir=$cwd | .transcript_path=$tr
     | .context_window.current_usage={cache_read_input_tokens:100,cache_creation_input_tokens:5,input_tokens:1}' \
    "$PROJECT_ROOT/tests/fixtures/session.json" > "$T/session.json"
}

# Sem exportar o PATH: os shims já trazem o caminho absoluto do programa real.
repaint_at() {
  echo "$1" > "$T/now"
  (PATH="$T/shims"; bash "$PROJECT_ROOT/bin/statusline.sh" < "$T/session.json")
}

@test "a warm repaint stays under the process ceiling" {
  local out count marker
  repaint_at 1799990000 >/dev/null      # aquece os caches
  rm -f "$T/execs.log" "$T/uncounted.log"
  # Um segundo depois, como em produção: um cache com o relógio na chave erra.
  out="$(sl_test_plain "$(repaint_at 1799990001)")"
  count="$(wc -l < "$T/execs.log" | tr -d ' ')"

  if [ -s "$T/uncounted.log" ]; then
    echo "O repaint chama um programa fora de COUNTED:"
    sort -u "$T/uncounted.log"
    echo "Prefira resolver em bash puro. Se não der, acrescente-o a COUNTED em"
    echo "tests/repaint/cost.bats; a partir daí ele conta para o teto."
    return 1
  fi

  # Widget que não renderiza não gasta: sem isto, um fixture que envelhece baixa
  # a conta em silêncio. O `worktree` fica de fora porque o repositório do teste
  # não é um.
  for marker in repo main ●1 '+10 -2' ☁ '$1.23' 'Flow 💰' 'Opus 5' 45k/200k 5h: BMAD '⎿'; do
    case "$out" in
      *"$marker"*) ;;
      *)
        echo "O fixture não renderiza '$marker', então esse widget não é medido."
        echo "Conserte o widget, ou o fixture em make_fixture."
        printf '%s\n' "$out"
        return 1 ;;
    esac
  done

  if [ "$count" -gt "$REPAINT_MAX_EXECS" ]; then
    echo "Repaint com cache quente: $count execuções, teto $REPAINT_MAX_EXECS."
    echo "Processo é o custo que faz a barra sumir. Antes de subir o teto: um jq só"
    echo "emitindo atribuições para eval, expansão de parâmetro no lugar de sed/cut/wc,"
    echo "e cache_by_mtime ou cache_by_ttl em volta do que sobrar."
    sort "$T/execs.log" | uniq -c | sort -rn
    return 1
  fi
  if [ "$count" -lt "$REPAINT_MIN_EXECS" ]; then
    echo "Repaint com cache quente: $count execuções, piso $REPAINT_MIN_EXECS."
    echo "Se você cortou processos, baixe os dois limites em tests/repaint/cost.bats."
    echo "Se não, o repaint escapou dos substitutos: algo redefine o PATH ou chama"
    echo "um programa por caminho absoluto."
    sort "$T/execs.log" | uniq -c | sort -rn
    return 1
  fi
}
