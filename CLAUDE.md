# claude-code-statusline

Statusline modular para o Claude Code, em bash. O README é a referência: contrato
de widget em "Escrevendo um widget", publicação em "Releases". Aqui só o que se
quebra sem perceber.

O comentário abaixo de cada título diz qual sensor cobre a seção. `pendente` é
regra que ainda depende de alguém lembrar; `julgamento` não tem como automatizar.

## Processo é o recurso escasso
<!-- sensor: tests/repaint/cost.bats -->

O Claude Code cancela a statusline que ainda roda quando chega um evento novo. Com
muitos processos por repaint, a barra some. O histórico está em `lib/config.sh`.

Devolva valor por variável (`sl_color_set`, `sl_cache_key_set`), não por `$( )`. O
sensor conta programas externos; o fork de um `$( )` sem programa dentro ele não vê.

## Bash 3.2, jq e git
<!-- sensor: ci "Smoke test under system bash 3.2" e a rodada em pt_BR, que usa o mesmo bash; pendente: stat e date chamados direto -->

O macOS só tem bash 3.2, e BSD e GNU divergem em `stat` e `date`: use `_sl_mtime`
e `lib/timefmt.sh`. O `jq` do Windows emite CR: use `sl_jq`.

## Número nunca passa pelo locale
<!-- sensor: ci "Run the test suite under a decimal-comma locale" -->

Em pt_BR o `printf` e o `awk` trocam ponto por vírgula. Programa externo aceita o
prefixo: `LC_ALL=C awk`. O `printf` é builtin e o ignora no bash 3.2: dentro da
função, `local LC_ALL=C`.

## A statusline nunca desaparece
<!-- sensor: tests/smoke.bats, tests/golden.bats; pendente: set -e no entrypoint e dependência ausente -->

Sem `set -e`, sem saída diferente de zero, sem stderr. Widget sem dado não imprime
nada; dependência ausente degrada.

## O layout existente não muda
<!-- sensor: julgamento -->

Quem usa já decorou a linha. Informação nova entra embaixo ou num widget opcional.

## Default da configuração em dois lugares
<!-- sensor: tests/config.bats -->

`lib/config.sh` e o Passo 5 de `commands/setup.md` mudam juntos.

## Testes
<!-- sensor: julgamento -->

`bats -r tests`. Leia `tests/helper.bash` antes de escrever um: no bash 3.2 só a
última asserção `[[ ]]` de cada teste é cobrada, então verde no macOS não basta.

## Commits e versão
<!-- sensor: ci "pr-title"; pendente: edição manual de versão e CHANGELOG -->

O squash usa o título da PR, e o release-please tira dele a versão: `fix` e `perf`
são patch, `feat` é minor. Nunca edite versão nem `CHANGELOG.md` à mão.
