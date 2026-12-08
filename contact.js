import { neon } from '@neondatabase/serverless';

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).end();
  const { name, email, message, subject } = req.body;
  const sql = neon(process.env.DATABASE_URL);
  await sql`
    INSERT INTO contact_messages (name, email, message, subject)
    VALUES (${name}, ${email}, ${message}, ${subject})
  `;
  return res.status(200).json({ ok: true });
}