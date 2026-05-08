// repositories/podcast.repository.js
const db = require('../config/database');

class PodcastRepository {
    // Create or update a podcast
    async createOrUpdate(podcastData) {
        const query = `
            INSERT INTO podcasts (
                feed_url, title, author, language, description, 
                image_url, website_url, categories, last_crawled
            ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
            ON CONFLICT (feed_url) 
            DO UPDATE SET
                title = EXCLUDED.title,
                author = EXCLUDED.author,
                language = EXCLUDED.language,
                description = EXCLUDED.description,
                image_url = EXCLUDED.image_url,
                website_url = EXCLUDED.website_url,
                categories = EXCLUDED.categories,
                last_crawled = EXCLUDED.last_crawled,
                updated_at = CURRENT_TIMESTAMP
            RETURNING id;
        `;

        const values = [
            podcastData.feed_url,
            podcastData.title,
            podcastData.author,
            podcastData.language,
            podcastData.description,
            podcastData.image_url,
            podcastData.website_url,
            podcastData.categories || [],
            podcastData.last_crawled || new Date()
        ];

        const result = await db.query(query, values);
        return result.rows[0].id;
    }

    // Find podcast by ID
    async findById(id) {
        const query = 'SELECT * FROM podcasts WHERE id = $1';
        const result = await db.query(query, [id]);
        return result.rows[0];
    }

    // Find podcast by feed URL
    async findByFeedUrl(feedUrl) {
        const query = 'SELECT * FROM podcasts WHERE feed_url = $1';
        const result = await db.query(query, [feedUrl]);
        return result.rows[0];
    }

    // Get podcasts that need crawling
    async findNeedingUpdate(hours) {
        // FIXED: No SQL injection - using parameterized query
        const query = `
            SELECT * FROM podcasts 
            WHERE last_crawled IS NULL 
               OR last_crawled < NOW() - ($1::text || ' hours')::interval
            ORDER BY last_crawled NULLS FIRST
            LIMIT 100;
        `;
        const result = await db.query(query, [hours]);
        return result.rows;
    }

    // Update episode count
    async updateEpisodeCount(podcastId) {
        const query = `
            UPDATE podcasts 
            SET episode_count = (
                SELECT COUNT(*) FROM episodes WHERE podcast_id = $1
            )
            WHERE id = $1
            RETURNING id;
        `;
        const result = await db.query(query, [podcastId]);
        return result.rows[0];
    }

    // Search podcasts
    async search(searchTerm, limit) {
        const query = `
            SELECT id, title, author, description, image_url, episode_count
            FROM podcasts
            WHERE title ILIKE $1 OR author ILIKE $1 OR description ILIKE $1
            ORDER BY 
                CASE 
                    WHEN title ILIKE $2 THEN 1
                    WHEN title ILIKE $1 THEN 2
                    ELSE 3
                END,
                episode_count DESC
            LIMIT $3;
        `;
        const result = await db.query(query, [`%${searchTerm}%`, `${searchTerm}%`, limit]);
        return result.rows;
    }

    // Get all podcasts (with pagination)
    async findAll(limit = 50, offset = 0) {
        const query = `
            SELECT id, title, author, image_url, episode_count, last_crawled
            FROM podcasts
            ORDER BY title
            LIMIT $1 OFFSET $2;
        `;
        const result = await db.query(query, [limit, offset]);
        return result.rows;
    }
    
    async count() {
        const query = 'SELECT COUNT(*) as total FROM podcasts';
        const result = await db.query(query);
        return parseInt(result.rows[0].total);
    }

    // Delete podcast
    async delete(id) {
        const query = 'DELETE FROM podcasts WHERE id = $1 RETURNING id';
        const result = await db.query(query, [id]);
        return result.rows[0];
    }
}

module.exports = new PodcastRepository();