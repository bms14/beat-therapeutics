export default function handler(req, res) {
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.send(`<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>BEAT Therapeutics — CMS</title>
  <script>
    window.onerror = function(msg, src, line, col, err) {
      document.body.innerHTML = '<pre style="color:red;padding:20px">Error: ' + msg + '\n' + src + ':' + line + '</pre>';
    };
  </script>
  <script src="https://unpkg.com/netlify-cms@^2.10.192/dist/netlify-cms.js"></script>
</head>
<body><div id="nc-root"></div>
</html>`);
}
