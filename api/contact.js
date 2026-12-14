// Optional Vercel Function for the contact form.
// Deploy ONLY after setting RESEND_API_KEY, CONTACT_TO, CONTACT_FROM securely
// in Vercel project environment variables. No credentials belong in GitHub.
export default async function handler(req, res) {
  if (req.method !== 'POST') { res.setHeader('Allow', 'POST'); return res.status(405).json({error:'Method not allowed'}); }
  const {name,email,organisation,message,consent,website} = req.body || {};
  if (website) return res.status(200).json({ok:true}); // honeypot
  if (!consent || !name || !email || !message || name.length > 150 || email.length > 254 || message.length > 6000 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return res.status(400).json({error:'Please complete all mandatory fields and accept the privacy notice.'});
  }
  if (!process.env.RESEND_API_KEY || !process.env.CONTACT_TO || !process.env.CONTACT_FROM) {
    return res.status(503).json({error:'The contact form is not yet configured. Please email info@beattherapeutics.com.'});
  }
  const clean = (s) => String(s || '').replace(/[<>]/g, '').slice(0,6000);
  const response = await fetch('https://api.resend.com/emails', {
    method:'POST', headers: {Authorization:`Bearer ${process.env.RESEND_API_KEY}`,'Content-Type':'application/json'},
    body:JSON.stringify({from:process.env.CONTACT_FROM,to:[process.env.CONTACT_TO],reply_to:email,subject:`BEAT website enquiry — ${clean(name).slice(0,90)}`,text:`Name: ${clean(name)}\nEmail: ${clean(email)}\nOrganisation: ${clean(organisation)}\n\n${clean(message)}`})
  });
  if (!response.ok) return res.status(502).json({error:'Unable to send the message. Please contact us by email.'});
  return res.status(200).json({ok:true});
}
