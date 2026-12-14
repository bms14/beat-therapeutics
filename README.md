# BEAT Therapeutics — Flutter Web handoff (Figma 2026)

**Código-fonte atualizado para revisão de desenvolvimento. Não publicar diretamente.**

A versão de referência é o Figma FINAL CANDIDATE, desktop `591:145` e mobile `591:511`. O conteúdo da Molecular Cancer, cabeçalho/figura completa, link DOI, menu News e navegação por secções foram integrados. A pré-visualização HTML é independente do Flutter e não é o site publicado.

## Abrir a referência HTML
Abrir `preview/index.html` após descompactar. Se necessário, servir a pasta por `python3 -m http.server 8000` e abrir `/preview/`. Os recursos são locais; as fontes dependem de Google Fonts. O formulário de pré-visualização não envia mensagens.

## Entrega ao Bruno
Ler primeiro **`docs/BRUNO_HANDOFF_PT.md`**, que contém o resumo, os testes efetuados e os pontos por validar. `docs/STATIC_QA.txt` e `docs/IMAGE_ASSET_INVENTORY.json` registam a auditoria. `docs/TEAM_LINKS.json` contém as ligações aprovadas. `assets/content/news.json` é a fonte dos três artigos; o ficheiro `preview/content.js` mantém a cópia sincronizada.

## Desenvolvimento
```bash
flutter create --platforms web --project-name beat_therapeutics_website .
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d chrome
flutter build web --release
```
Verificar diffs se gerar scaffolding. A workflow GitHub Actions compila e testa em CI; não faz deploy. A configuração Vercel é para revisão em staging. Não há credenciais no ZIP.

## Antes do lançamento
Substituir a imagem Science stage 4 pela última exportação do Figma (ver handoff); executar compilação, QA visual, navegação e testes reais de URLs. A conta GitHub ligada não tem autorização de escrita. O formulário Vercel requer configuração segura, teste e proteção anti-abuso; a política de privacidade requer aprovação. Nenhum site foi publicado. Não há CMS ainda. A auditoria desta entrega é estática, não uma certificação de produção.
