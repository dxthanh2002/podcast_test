const express = require('express');
const router = express.Router();
const crawlerService = require('../services/crawler.service');
// const podcastRepository = require('../../repositories/podcast.repository');
const { authenticateToken } = require('../middleware/auth.middleware');
const podcastRepository = require('../repositories/podcast.repository');
const episodeRepository = require('../repositories/episode.repository');


// GET /api/podcasts - List all podcasts
router.get('/', async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 20;
        const offset = (page - 1) * limit;

        const podcasts = await podcastRepository.findAll(limit, offset);
        const total = await podcastRepository.count();

        res.json({
            data: podcasts,
            page,
            limit,
            total,
            pages: Math.ceil(total / limit)
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// GET /api/podcasts/search?q=term - Search podcasts
router.get('/search', async (req, res) => {
    try {
        const { q } = req.query;
        if (!q || q.length < 2) {
            return res.status(400).json({ error: 'Search query must be at least 2 characters' });
        }

        // limit 20
        const podcasts = await podcastRepository.search(q, 20);
        res.json(podcasts);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});


// GET /api/podcasts/:id - Get podcast details
router.get('/:id', async (req, res) => {
    try {
        const podcast = await podcastRepository.findById(req.params.id);
        if (!podcast) {
            return res.status(404).json({ error: 'Podcast not found' });
        }

        const episodes = await episodeRepository.findByPodcastId(req.params.id, 50, 0);
        const episodeCount = await episodeRepository.countByPodcastId(req.params.id);

        res.json({
            ...podcast,
            episodes,
            episode_count: episodeCount
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});


// GET /api/podcasts/:id/episodes - Get podcast episodes
router.get('/:id/episodes', async (req, res) => {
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

// POST /api/podcasts/add - Add new podcast (auth)
router.post('/add', authenticateToken, async (req, res) => {
    try {
        const { feedUrl } = req.body;
        
        if (!feedUrl) {
            return res.status(400).json({ error: 'Feed URL is required' });
        }

        // Check if already exists
        const existing = await podcastRepository.findByFeedUrl(feedUrl);
        if (existing) {
            return res.status(409).json({ 
                error: 'Podcast already exists',
                id: existing.id,
                title: existing.title
            });
        }

        const result = await crawlerService.savePodcast(feedUrl);
        
        res.status(201).json({
            message: 'Podcast added successfully',
            id: result.podcastId,
            title: result.title,
            episodeCount: result.episodeCount
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// DELETE /api/podcasts/:id - Delete podcast (auth)
router.delete('/:id', authenticateToken, async (req, res) => {
    try {
        const deleted = await podcastRepository.delete(req.params.id);
        if (!deleted) {
            return res.status(404).json({ error: 'Podcast not found' });
        }
        
        res.json({ message: 'Podcast deleted successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

module.exports = router;