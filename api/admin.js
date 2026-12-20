const CONFIG_YAML = `backend:
  name: github
  repo: bms14/beat-therapeutics
  branch: staging
  base_url: https://beat-therapeutics-git-staging-bms14s-projects.vercel.app
  auth_endpoint: /api/oauth

media_folder: assets/news
public_folder: assets/news

collections:
  - name: news
    label: "Notícias"
    files:
      - name: articles
        label: "Artigos"
        file: assets/content/news.json
        fields:
          - name: articles
            label: "Lista de artigos"
            widget: list
            fields:
              - { name: id, label: "ID", widget: string }
              - { name: category, label: "Categoria", widget: string }
              - { name: date, label: "Data curta", widget: string }
              - { name: articleDate, label: "Data completa", widget: string, required: false }
              - { name: title, label: "Título curto", widget: string }
              - { name: summary, label: "Resumo", widget: text }
              - { name: headline, label: "Título do artigo", widget: string }
              - { name: standfirst, label: "Introdução", widget: text }
              - { name: image, label: "Imagem do card", widget: image }
              - { name: articleImage, label: "Imagem do artigo", widget: image, required: false }
              - name: body
                label: "Parágrafos"
                widget: list
                field: { name: paragraph, widget: text }
              - name: links
                label: "Links"
                widget: list
                fields:
                  - { name: label, widget: string }
                  - { name: url, widget: string }
`;

export default function handler(req, res) {
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader('Cache-Control', 'no-store');
  res.send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>BEAT Therapeutics — CMS</title>
</head>
<body>
<script>
  window.CMS_MANUAL_INIT = true;
</script>
<script src="https://unpkg.com/netlify-cms@^2.10.192/dist/netlify-cms.js"></script>
<script>
(function() {
  var yaml = ${JSON.stringify(CONFIG_YAML)};

  function parseConfig() {
    // jsyaml is exposed globally by netlify-cms bundle
    if (typeof jsyaml === 'undefined') {
      return window.CMS && window.CMS.default
        ? null
        : null;
    }
    return jsyaml.load(yaml);
  }

  function init() {
    if (!window.CMS) {
      setTimeout(init, 50);
      return;
    }
    var config;
    try {
      config = parseConfig();
    } catch (e) {
      document.body.innerHTML = '<pre style="padding:20px;color:red">Config parse error: ' + e.message + '</pre>';
      return;
    }
    if (!config) {
      setTimeout(init, 50);
      return;
    }
    window.CMS.init({ config: config });
  }

  init();
})();
</script>
</body>
</html>`);
}
