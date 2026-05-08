// src/config/database.js
const { Pool } = require('pg');
require('dotenv').config();

class Database {
    constructor() {
        this.pool = null;
        this.isConnected = false;
    }

    // Initialize connection pool
    async connect() {
        try {
            this.pool = new Pool({
                host: process.env.DB_HOST,
                port: process.env.DB_PORT,
                database: process.env.DB_NAME,
                user: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                
                // Connection pool settings
                max: 20,                          // Maximum number of clients
                idleTimeoutMillis: 30000,          // Close idle clients after 30 seconds
                connectionTimeoutMillis: 5000,      // Return error after 5 seconds if connection fails
                
                // Health check
                keepAlive: true,
                keepAliveInitialDelayMillis: 10000
            });

            // Test connection
            const client = await this.pool.connect();
            const result = await client.query('SELECT NOW() as time');
            client.release();

            this.isConnected = true;
            console.log('✅ Database connected at:', result.rows[0].time);
            
            // Setup event handlers
            this.setupEventHandlers();
            
            return this.pool;
            
        } catch (error) {
            console.error('❌ Database connection failed:', error.message);
            this.isConnected = false;
            throw error;
        }
    }

    // Event handlers for pool
    setupEventHandlers() {
        this.pool.on('connect', (client) => {
            console.log('📊 New database client connected');
        });

        this.pool.on('error', (err, client) => {
            console.error('❌ Unexpected database error:', err);
            this.isConnected = false;
        });

        this.pool.on('remove', (client) => {
            console.log('📊 Database client removed');
        });
    }

    // Execute query with parameters
    async query(text, params = []) {
        const start = Date.now();
        
        try {
            if (!this.isConnected || !this.pool) {
                throw new Error('Database not connected');
            }

            const result = await this.pool.query(text, params);
            
            // Log slow queries (over 1 second)
            const duration = Date.now() - start;
            if (duration > 1000) {
                console.warn(`⚠️ Slow query (${duration}ms):`, text.substring(0, 100) + '...');
            }
            
            return result;
            
        } catch (error) {
            console.error('❌ Query error:', error.message);
            throw error;
        }
    }

    // Execute multiple queries in transaction
    async transaction(callback) {
        const client = await this.pool.connect();
        
        try {
            await client.query('BEGIN');
            const result = await callback(client);
            await client.query('COMMIT');
            return result;
        } catch (error) {
            await client.query('ROLLBACK');
            throw error;
        } finally {
            client.release();
        }
    }

    // Get a single client (for transactions)
    async getClient() {
        if (!this.isConnected || !this.pool) {
            throw new Error('Database not connected');
        }
        return await this.pool.connect();
    }

    // Check database health
    async healthCheck() {
        try {
            const result = await this.query('SELECT 1 as health');
            return {
                status: 'healthy',
                connected: this.isConnected,
                timestamp: new Date().toISOString(),
                poolTotal: this.pool?.totalCount || 0,
                poolIdle: this.pool?.idleCount || 0,
                poolWaiting: this.pool?.waitingCount || 0
            };
        } catch (error) {
            return {
                status: 'unhealthy',
                connected: false,
                error: error.message,
                timestamp: new Date().toISOString()
            };
        }
    }

    // Close all connections
    async disconnect() {
        if (this.pool) {
            await this.pool.end();
            this.isConnected = false;
            console.log('📊 Database disconnected');
        }
    }
}

// Create singleton instance
const db = new Database();

// Export connection function and db instance
module.exports = {
    connectDb: async () => {
        await db.connect();
        return db;
    },
    db: db,
    query: (text, params) => db.query(text, params)
};