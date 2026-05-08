// repositories/episode.repository.js
const db = require('../config/database');

class EpisodeRepository {
    // Create or update an episode
    async createOrUpdate(podcastId, episodeData) {
        const query = `
            INSERT INTO episodes (
                podcast_id, guid, title, description, audio_url,
                audio_length, duration, publish_date
            ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
            ON CONFLICT (guid) 
            DO UPDATE SET
                title = EXCLUDED.title,
                description = EXCLUDED.description,
                audio_url = EXCLUDED.audio_url,
                audio_length = EXCLUDED.audio_length,
                duration = EXCLUDED.duration,
                publish_date = EXCLUDED.publish_date,
                updated_at = CURRENT_TIMESTAMP
            RETURNING id;
        `;

        const values = [
            podcastId,
            episodeData.guid,
            episodeData.title,
            episodeData.description,
            episodeData.audio_url,
            episodeData.audio_length || 0,
            episodeData.duration,
            episodeData.publish_date
        ];

        const result = await db.query(query, values);
        return result.rows[0]?.id;
    }

    // Find episode by ID
    async findById(id) {
        const query = `
            SELECT e.*, p.title as podcast_title, p.author as podcast_author
            FROM episodes e
            JOIN podcasts p ON e.podcast_id = p.id
            WHERE e.id = $1;
        `;
        const result = await db.query(query, [id]);
        return result.rows[0];
    }

    // Find episodes by podcast ID
    async findByPodcastId(podcastId, limit = 50, offset = 0) {
        const query = `
            SELECT id, title, description, audio_url, duration, publish_date
            FROM episodes
            WHERE podcast_id = $1
            ORDER BY publish_date DESC
            LIMIT $2 OFFSET $3;
        `;
        const result = await db.query(query, [podcastId, limit, offset]);
        return result.rows;
    }

    // Find episode by GUID
    async findByGuid(guid) {
        const query = 'SELECT * FROM episodes WHERE guid = $1';
        const result = await db.query(query, [guid]);
        return result.rows[0];
    }

    // Get recent episodes across all podcasts
    async findRecent(limit = 20) {
        const query = `
            SELECT 
                e.id, e.title, e.description, e.audio_url, 
                e.duration, e.publish_date,
                p.id as podcast_id, p.title as podcast_title, 
                p.image_url as podcast_image
            FROM episodes e
            JOIN podcasts p ON e.podcast_id = p.id
            WHERE e.publish_date IS NOT NULL
            ORDER BY e.publish_date DESC
            LIMIT $1;
        `;
        const result = await db.query(query, [limit]);
        return result.rows;
    }

    // Get episodes by date range
    async findByDateRange(startDate, endDate, limit = 100) {
        const query = `
            SELECT e.*, p.title as podcast_title
            FROM episodes e
            JOIN podcasts p ON e.podcast_id = p.id
            WHERE e.publish_date BETWEEN $1 AND $2
            ORDER BY e.publish_date DESC
            LIMIT $3;
        `;
        const result = await db.query(query, [startDate, endDate, limit]);
        return result.rows;
    }

    // Search episodes
    async search(searchTerm, limit = 20) {
        const query = `
            SELECT 
                e.id, e.title, e.description, e.publish_date,
                p.id as podcast_id, p.title as podcast_title
            FROM episodes e
            JOIN podcasts p ON e.podcast_id = p.id
            WHERE e.title ILIKE $1 OR e.description ILIKE $1
            ORDER BY e.publish_date DESC
            LIMIT $2;
        `;
        const result = await db.query(query, [`%${searchTerm}%`, limit]);
        return result.rows;
    }

    // Count episodes for a podcast
    async countByPodcastId(podcastId) {
        const query = 'SELECT COUNT(*) FROM episodes WHERE podcast_id = $1';
        const result = await db.query(query, [podcastId]);
        return parseInt(result.rows[0].count);
    }

    // Delete episode
    async delete(id) {
        const query = 'DELETE FROM episodes WHERE id = $1 RETURNING id';
        const result = await db.query(query, [id]);
        return result.rows[0];
    }

    // Delete episodes older than date
    async deleteOlderThan(date) {
        const query = 'DELETE FROM episodes WHERE publish_date < $1 RETURNING id';
        const result = await db.query(query, [date]);
        return result.rowCount;
    }
}

module.exports = new EpisodeRepository();