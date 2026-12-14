# BEAT Therapeutics — entrega técnica ao Bruno | 30 novembro 2026

## Fonte oficial
- Desktop Figma: https://www.figma.com/design/Gppn3YzvPxjMI1qf0WIFbj/Beat-therapeutics?node-id=591-145
- Mobile Figma: https://www.figma.com/design/Gppn3YzvPxjMI1qf0WIFbj/Beat-therapeutics?node-id=591-511
- Notícia Molecular Cancer desktop: node 793:501; mobile: 793:531.
- O repositório de Bruno é `bms14/beat-therapeutics`; a conta ligada apenas tem acesso de leitura. Nada foi publicado ou alterado no GitHub/Vercel.

## Alterações nesta entrega
- Homepage: hierarquia do Hero corrigida; sete âncoras do menu (Science, Pipeline, Our story, Team, Partners, News, Get in touch); os dois CTA apontam para as secções correspondentes. Menu mobile fecha ao selecionar uma opção.
- Science: quatro etapas com textos e imagens próprias. Etapas 1–3 idênticas em SHA-1 ao Figma. **Etapa 4: o PNG `4.png` do ZIP, agora `science_stage_4.png`, é uma versão anterior. Substituir pelo original da imagem Figma 349:186 (hash 8e9fa8f93578271186fca9d1ff339c1e57880385); a transferência do original falhou.** Não usar screenshot da página inteira.
- Pipeline: quatro estágios e quatro áreas terapêuticas; referência Matos et al. atualizada para 2026 e ligada ao DOI aprovado (https://doi.org/10.1186/s12943-026-02847-8). Preservados os restantes DOI.
- Our Story: texto e fotografia preservados.
- Team: seis retratos PNG convertidos dos PDF fornecidos; os PDF originais estão em `docs/source_portraits`. Confirmados os 18 destinos LinkedIn/ORCID/email contra Figma e `docs/TEAM_LINKS.json`; o endereço Catarina está correto. Biografias e cargos mantidos. Mobile tem ação More + para abrir biografia. Verificar os retratos e a atualidade dos cargos antes da publicação.
- Partners: 16 logos financiamento/prémios, 7 rede; todos os 23 recursos e ordem verificados contra inventário; alguns foram recodificados na versão de origem. Figma não atribui hiperligações a esses logos — não foram inventadas.
- News: três notícias em ordem cronológica descendente, cartão Molecular Cancer com cabeçalho e descrição curta aprovada, notícia completa com imagem integral, cinco bullet points, DOI, arquivo e carrossel mobile. Ambas as imagens novas são byte-a-byte as da Image Library (hashes no inventário).
- Contact: acrescentada segunda frase do Figma, contactos em secção separada, ligações email e LinkedIn, validação de email e consentimento. Footer com Contact, LinkedIn e Privacy Policy.
- Preview HTML/CSS/JS atualizado em paralelo. A preview é apenas referência e NÃO envia mensagens.

## QA e limitações reais
- Executado: `python scripts/validate_handoff.py`, leitura e descodificação de imagens, correspondência dos dados e dos destinos no Figma, sintaxe JavaScript por Node. Relatório `STATIC_QA.txt`.
- Não executado: Flutter SDK ausente neste ambiente, portanto `flutter analyze`, `flutter test` e `flutter build web` ainda por executar. Chromium bloqueou navegação HTTP local e file://; o ensaio isolado não terminou. Não há validação visual/dinâmica final no browser. O texto e a estrutura são implementados, mas a fidelidade pixel-a-pixel continua por verificar. URLs externas comparadas com o Figma, sem confirmação HTTP de destino. Não foi enviado email nem confirmada entrega.
- Corrigir etapa 4 antes do sign-off, e verificar dimensões desktop/mobile e estados das interações. Verificar navegação nos headings, botões Hero, quatro etapas, quatro áreas, todos os DOI, seis bios, 18 ícones, 23 logos, carrossel/arquivo, as três notícias, retorno, formulário, footer. Testar 320/390/768/1024/1440 px e teclado.
- O conteúdo científico é o aprovado no Figma. O valor de 20× refere-se a paclitaxel no modelo resistente; caso se queira especificar a classe, confirmar editorialmente com a BEAT antes de alterar. Confirmar DOI/IF e data de publicação antes do lançamento.
- O contacto depende de `RESEND_API_KEY`, `CONTACT_TO` e `CONTACT_FROM` no ambiente Vercel; configurar e testar endpoint e proteção anti-spam/rate-limit. A Privacy Policy permanece uma página provisória, a aprovar antes da produção. CMS não implementado.

## Integração
1. Descompactar e criar uma branch de staging a partir do repositório de desenvolvimento, nunca substituir o `main` publicado diretamente.
2. Comparar ficheiros, completar scaffolding Flutter Web se necessário, e executar `flutter pub get`, `dart format lib test`, `flutter analyze`, `flutter test`, `flutter run -d chrome`, `flutter build web --release`.
3. Corrigir falhas de compilação, confirmar visual/interações contra os frames acima e testar as ligações externamente, em sessão anónima quando aplicável. Não publicar se o teste falhar.
4. Configurar staging Vercel e testar formulário com credenciais seguras; obter aprovação BEAT para publicação. Se usar GitHub Pages, confirmar base-href/roteamento e backend separado (o endpoint Vercel não funciona no Pages estático).
