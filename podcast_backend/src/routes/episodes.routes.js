// api/routes/episodes.js
const express = require('express');
const router = express.Router();
const episodeRepository = require('../repositories/episode.repository');
const podcastRepository = require('../repositories/podcast.repository');
const { authenticateToken } = require('../middleware/auth.middleware');

// GET /api/episodes/search?q=term - Search episodes
router.get('/search', async (req, res) => {
    try {
        const { q } = req.query;
        if (!q || q.length < 2) {
            return res.status(400).json({ error: 'Search query must be at least 2 characters' });
        }

        const episodes = await episodeRepository.search(q, 20);
        res.json(episodes);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// GET /api/episodes/:id - Get episode details
router.get('/:id', async (req, res) => {
    try {
        const episode = await episodeRepository.findById(req.params.id);

        if (!episode) {
            return res.status(404).json({ error: 'Episode not found' });
        }

        res.json(episode);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// GET /api/episodes/podcast/:id - Episodes by podcast
router.get('/podcast/:id', async (req, res) => {
    try {
        const podcastId = req.params.id;

        // Check if podcast exists
        const podcast = await podcastRepository.findById(podcastId);
        if (!podcast) {
            return res.status(404).json({ error: 'Podcast not found' });
        }

        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 20;
        const offset = (page - 1) * limit;

        const [episodes, total] = await Promise.all([
            episodeRepository.findByPodcastId(podcastId, limit, offset),
            episodeRepository.countByPodcastId(podcastId)
        ]);

        res.json({
            podcast: {
                id: podcast.id,
                title: podcast.title,
                image: podcast.image_url
            },
            data: episodes,
            page,
            limit,
            total,
            pages: Math.ceil(total / limit)
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// actually we don't need to delete
// DELETE /api/episodes/:id - Delete episode (auth)
router.delete('/:id', authenticateToken, async (req, res) => {
    try {
        const deleted = await episodeRepository.delete(req.params.id);
        if (!deleted) {
            return res.status(404).json({ error: 'Episode not found' });
        }

        res.json({ message: 'Episode deleted successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

module.exports = router;
