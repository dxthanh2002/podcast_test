// services/authService.js
const jwt = require('jsonwebtoken');
const db = require('../config/database');

class AuthService {
    // This ONE function does everything!
    async authenticate(device_id) {
        try {
            // 1. Check if user exists
            let user = await db.query(
                'SELECT * FROM users WHERE device_id = $1',
                [device_id]
            );
            
            // 2. If not, create new user
            if (user.rows.length === 0) {
                const newUser = await db.query(
                    `INSERT INTO users (device_id, last_login) 
                     VALUES ($1, NOW()) 
                     RETURNING *`,
                    [device_id]
                );
                user = newUser;
            } else {
                // Update last login
                await db.query(
                    'UPDATE users SET last_login = NOW() WHERE id = $1',
                    [user.rows[0].id]
                );
            }
            
            // 3. Create token (expires in 30 days)
            const token = jwt.sign(
                { userId: user.rows[0].id },
                process.env.JWT_SECRET,
                { expiresIn: '30d' }
            );
            
            // 4. Calculate expiration (30 days from now)
            const expiresAt = new Date();
            expiresAt.setDate(expiresAt.getDate() + 30);
            
            // 5. Save session (delete old ones first)
            await db.query('DELETE FROM sessions WHERE user_id = $1', [user.rows[0].id]);
            
            await db.query(
                'INSERT INTO sessions (user_id, token, expires_at) VALUES ($1, $2, $3)',
                [user.rows[0].id, token, expiresAt]
            );
            
            // 6. Return user and token
            return {
                success: true,
                user: {
                    id: user.rows[0].id,
                    device_id: user.rows[0].device_id,
                    name: user.rows[0].name,
                    createdAt: user.rows[0].created_at
                },
                token,
                expiresAt
            };
            
        } catch (error) {
            console.error('Auth error:', error);
            return {
                success: false,
                error: 'Authentication failed'
            };
        }
    }
    
    async logout(token) {
        await db.query('DELETE FROM sessions WHERE token = $1', [token]);
        return { success: true };
    }
}

module.exports = new AuthService();