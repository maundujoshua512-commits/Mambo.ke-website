import { neon } from '@neondatabase/serverless';

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const { name, email, message, subject } = req.body;

    if (!message) {
      return res.status(400).json({ error: 'Message required' });
    }

    const sql = neon(process.env.DATABASE_URL);

    await sql`
      CREATE TABLE IF NOT EXISTS contacts (
        id SERIAL PRIMARY KEY,
        name TEXT,
        email TEXT,
        message TEXT,
        subject TEXT,
        created_at TIMESTAMP DEFAULT NOW()
      )
    `;

    // Add subject column if old table exists without it
    await sql`ALTER TABLE contacts ADD COLUMN IF NOT EXISTS subject TEXT`;

    await sql`
      INSERT INTO contacts (name, email, message, subject)
      VALUES (${name || ''}, ${email || ''}, ${message}, ${subject || 'contact'})
    `;

    return res.status(200).json({ success: true });

  } catch (error) {
    console.error(error);
    return res.status(500).json({ error: 'Failed to save message', details: error.message });
  }
}
