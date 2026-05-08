const fs = require('fs');
const path = require('path');
const { connectDb, db } = require('../config/database');

async function deploySchema() {
    try {
        await connectDb();

        const schemaPath = path.join(__dirname, '../models/schema.sql');
        let schemaSql = fs.readFileSync(schemaPath, 'utf8');

        // Remove psql specific commands (lines starting with \c)
        schemaSql = schemaSql.replace(/^\\c\s+.*$/gm, '');

        console.log('Deploying schema...');
        await db.query(schemaSql);
        console.log('Schema deployed successfully!');

        // Check tables created
        const res = await db.query(`
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public'
        `);
        console.log('Tables in database:');
        res.rows.forEach(row => console.log('- ' + row.table_name));

        await db.disconnect();
    } catch (err) {
        console.error('Failed to deploy schema:', err);
        if (db) await db.disconnect();
        process.exit(1);
    }
}

deploySchema();
