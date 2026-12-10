# Changelog

## [0.5.3](https://github.com/nidelson/claude-code-statusline/compare/v0.5.2...v0.5.3) (2026-12-10)


### Bug Fixes

* **flow:** cache do fetcher inválido em locale de vírgula decimal ([#34](https://github.com/nidelson/claude-code-statusline/issues/34)) ([a7a615b](https://github.com/nidelson/claude-code-statusline/commit/a7a615bb852677b50234c66bda3bd60b8c98c41d))
* percentual decimal sumia da barra e distorcia a previsão em pt_BR ([#38](https://github.com/nidelson/claude-code-statusline/issues/38)) ([b332113](https://github.com/nidelson/claude-code-statusline/commit/b3321139c7f1f8524b44d0fa5e12522503155dab))
* **tips:** custo do cache sempre com ponto decimal ([#36](https://github.com/nidelson/claude-code-statusline/issues/36)) ([baeefd6](https://github.com/nidelson/claude-code-statusline/commit/baeefd6106d688541a31ab463a5863447f6d7bfd))


### Performance Improvements

* **flow:** a linha pronta volta a vir do cache ([#39](https://github.com/nidelson/claude-code-statusline/issues/39)) ([0c2e894](https://github.com/nidelson/claude-code-statusline/commit/0c2e8944510a375646e44ab52ffa99ae991954a0))

## [0.5.2](https://github.com/nidelson/claude-code-statusline/compare/v0.5.1...v0.5.2) (2026-09-02)


### Bug Fixes

* vocabulário das dicas ([#31](https://github.com/nidelson/claude-code-statusline/issues/31)) ([8f3a4b5](https://github.com/nidelson/claude-code-statusline/commit/8f3a4b54b706d4cea3583af3c63d73bcc2b3c59f))


### Performance Improvements

* corta os forks que faziam o repaint ser cancelado ([#33](https://github.com/nidelson/claude-code-statusline/issues/33)) ([1a519e1](https://github.com/nidelson/claude-code-statusline/commit/1a519e15b40dc17a231525ba3756afaacd19b9b4))

## [0.5.1](https://github.com/nidelson/claude-code-statusline/compare/v0.5.0...v0.5.1) (2026-08-19)


### Bug Fixes

* lock órfão travava a busca do Flow para sempre ([#28](https://github.com/nidelson/claude-code-statusline/issues/28)) ([2f72b2d](https://github.com/nidelson/claude-code-statusline/commit/2f72b2da80f8cc491020f3f764bef73dabf876d9))

## [0.5.0](https://github.com/nidelson/claude-code-statusline/compare/v0.4.0...v0.5.0) (2026-08-19)


### Features

* a dica que explica o bloqueio projetado ([#25](https://github.com/nidelson/claude-code-statusline/issues/25)) ([f390cc4](https://github.com/nidelson/claude-code-statusline/commit/f390cc42fc940571fbd3ebf077d0f780de0aa1b8))
* dicas de custo de cache ([#27](https://github.com/nidelson/claude-code-statusline/issues/27)) ([3b9835a](https://github.com/nidelson/claude-code-statusline/commit/3b9835aea24cf887edaf0486e8b1b1bf3c48eddd))

## [0.4.0](https://github.com/nidelson/claude-code-statusline/compare/v0.3.0...v0.4.0) (2026-08-16)


### Features

* o widget sprint passa a vir com o próprio leitor ([#23](https://github.com/nidelson/claude-code-statusline/issues/23)) ([af84400](https://github.com/nidelson/claude-code-statusline/commit/af84400d36287b69d9ab80c741c18aa356183c63))

## [0.3.0](https://github.com/nidelson/claude-code-statusline/compare/v0.2.0...v0.3.0) (2026-08-16)


### Features

* launcher resolve a versão instalada e permite rodar o checkout ([#19](https://github.com/nidelson/claude-code-statusline/issues/19)) ([ff4ba3e](https://github.com/nidelson/claude-code-statusline/commit/ff4ba3efc1db6889860b5c6e117af20fa2e8d38f))
* reordena o default e corrige quatro afirmações do README ([#22](https://github.com/nidelson/claude-code-statusline/issues/22)) ([c679701](https://github.com/nidelson/claude-code-statusline/commit/c679701dbd406d5397291caafe48a4beae95fcbc))
* rotula o widget flow com o nome do provedor ([#21](https://github.com/nidelson/claude-code-statusline/issues/21)) ([07e49bd](https://github.com/nidelson/claude-code-statusline/commit/07e49bddc0121a3b366046c74526331d02ec9f39))

## [0.2.0](https://github.com/nidelson/claude-code-statusline/compare/v0.1.0...v0.2.0) (2026-08-15)


### Features

* alarme de gravação de cache na última troca ([844be9e](https://github.com/nidelson/claude-code-statusline/commit/844be9e44ac8c64693fecd489049e41e4fbbd6f8))
* countdown de expiração do prompt cache ([3e4263e](https://github.com/nidelson/claude-code-statusline/commit/3e4263ea7fde69cbe562c0c32a46df98c25e3ac4))
* data de renovação no flow, ancorada em quem está em alerta ([1ede9a2](https://github.com/nidelson/claude-code-statusline/commit/1ede9a25e7765c3fd7604e8a76808214525ee6b0))
* default de instalação com doze widgets, e correção de dois testes dependentes do relógio ([7906840](https://github.com/nidelson/claude-code-statusline/commit/7906840cc0cdaaa1f5858d5e05d56eba4b84e559))
* instalação grava padding 0 no settings.json ([9128bf1](https://github.com/nidelson/claude-code-statusline/commit/9128bf17122f721b8ec65f3301d6aeacf850d69f))
* previsão de bloqueio no flow e no rate-forecast ([5b4065a](https://github.com/nidelson/claude-code-statusline/commit/5b4065ac6199b0b929ec51d1ea052341cffaff79))
* projeção só aparece quando pede reação, e flow ganha dois segmentos com emoji ([a62dfc4](https://github.com/nidelson/claude-code-statusline/commit/a62dfc4c15ef426df0a86da69f48d2763df0debe))
* rótulo da metodologia no widget sprint ([ae75e91](https://github.com/nidelson/claude-code-statusline/commit/ae75e91b7136ae29530b3a28cf193c269a462aca))
* suporte a Windows via Git Bash ([edd0bf1](https://github.com/nidelson/claude-code-statusline/commit/edd0bf16da32a3ed787186f23a0d02af1b9ce043))
* terceiro segmento do flow, e falha que não apaga o que já foi lido ([ff83f8b](https://github.com/nidelson/claude-code-statusline/commit/ff83f8b0bc8a049ef76fc82a876a227a647ff6be))


### Bug Fixes

* previsão de 7d calibrada pela janela, e helper embarcado no plugin ([94e91fc](https://github.com/nidelson/claude-code-statusline/commit/94e91fceef89e4495836040a3752c1b02b4b9d63))
* remove package-name do release-please para casar com a tag existente ([48caaf9](https://github.com/nidelson/claude-code-statusline/commit/48caaf9c949794c4c91e248754d140c6b630324a))
* uma regra de arredondamento para todos os percentuais ([d23abf6](https://github.com/nidelson/claude-code-statusline/commit/d23abf68074a7bc86008790dc38b28e19b341840))
