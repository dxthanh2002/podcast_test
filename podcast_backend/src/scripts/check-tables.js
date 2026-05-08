const { connectDb, db } = require('../config/database');

async function checkTables() {
    try {
        await connectDb();

        const res = await db.query(`
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public'
        `);
        console.log('Tables in database:');
        res.rows.forEach(row => console.log('- ' + row.table_name));

        await db.disconnect();
    } catch (err) {
        console.error('Failed to check tables:', err);
        if (db) await db.disconnect();
        process.exit(1);
    }
}

checkTables();
