#!/usr/bin/env bash
# Recusa um título de PR que o release-please não entenderia.
#
# O squash usa o título da PR como mensagem do commit, e o release-please tira
# dela a versão e o CHANGELOG. Um título fora do formato não dá erro em lugar
# nenhum: a mudança entra na main e some da release.

title="${1:-}"
pattern='^(feat|fix|perf|docs|test|ci|chore|refactor|revert|build|style)(\([^()]+\))?!?: [^ ]'

[[ "$title" =~ $pattern ]] && exit 0

cat <<MSG
Título recusado: '$title'

Use Conventional Commits: 'tipo: descrição' ou 'tipo(escopo): descrição'.

  feat                 minor
  fix, perf, revert    patch
  tipo com '!' (feat!) major
  docs, test, ci, chore, refactor, build, style   não entram na release

Edite o título da PR; o check roda de novo sozinho.
MSG
exit 1
