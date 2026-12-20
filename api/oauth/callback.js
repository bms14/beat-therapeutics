export default async function handler(req, res) {
  const { code } = req.query;

  if (!code) {
    res.status(400).send('Missing code');
    return;
  }

  const tokenRes = await fetch('https://github.com/login/oauth/access_token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
    body: JSON.stringify({
      client_id: process.env.OAUTH_CLIENT_ID,
      client_secret: process.env.OAUTH_CLIENT_SECRET,
      code,
    }),
  });

  const { access_token, error } = await tokenRes.json();

  if (error || !access_token) {
    res.send(`<script>
      window.opener.postMessage('authorization:github:error:${JSON.stringify({ error: error || 'No token' })}', '*');
      window.close();
    </script>`);
    return;
  }

  res.send(`<script>
    const msg = JSON.stringify({ token: '${access_token}', provider: 'github' });
    window.opener.postMessage('authorization:github:success:' + msg, '*');
    window.close();
  </script>`);
}
