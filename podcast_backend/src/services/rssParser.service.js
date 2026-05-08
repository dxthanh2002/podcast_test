const Parser = require('rss-parser');
const parser = new Parser({
    customFields: {
        feed: ['itunes:author', 'itunes:image', 'itunes:categories'],
        item: ['itunes:duration', 'itunes:episode', 'itunes:season', 'enclosure']
    }
});

class RSSParserService {
    async parseFeed(feedUrl) {
        try {
            const feed = await parser.parseURL(feedUrl);
            return this.normalizeFeed(feed, feedUrl);
        } catch (error) {
            console.error(`Error parsing feed ${feedUrl}:`, error);
            throw error;
        }
    }

    normalizeFeed(feed, feedUrl) {
        return {
            feed_url: feedUrl,
            title: feed.title || 'Unknown Title',
            author: feed.itunes?.author || feed.author || null,
            language: feed.language || null,
            description: feed.description || feed.itunes?.summary || null,
            image_url: feed.itunes?.image || feed.image?.url || null,
            website_url: feed.link || null,
            categories: feed.itunes?.categories ? 
                feed.itunes.categories.map(c => c.name || c) : [],
            episodes: feed.items.map(item => this.normalizeEpisode(item))
        };
    }

    normalizeEpisode(item) {
        // Extract audio URL from enclosure
        let audioUrl = null;
        if (item.enclosure && item.enclosure.url) {
            audioUrl = item.enclosure.url;
        } else if (item['content:encoded']?.match(/mp3/)) {
            // Fallback: try to find mp3 URL in content
            const match = item['content:encoded'].match(/https?:\/\/[^\s"]+\.mp3/);
            audioUrl = match ? match[0] : null;
        }

        return {
            guid: item.guid || item.id || null,
            title: item.title || 'Untitled Episode',
            description: item.contentSnippet || item.content || item.description || null,
            audio_url: audioUrl,
            audio_length: item.enclosure?.length ? parseInt(item.enclosure.length) : null,
            duration: item.itunes?.duration || null,
            publish_date: item.pubDate ? new Date(item.pubDate) : null
        };
    }
    
    validateFeed(feed) {
        if (!feed.title || !feed.episodes || feed.episodes.length === 0) {
            return false
        }

        // Check if at least one episode has audio
        const hasValidEpisode = feed.episodes.some(ep => ep.audio_url);
        if (!hasValidEpisode) {
            return false
        }
        
        return true
    }

    async extractFeed(url) {
        try {
            const feed = await this.parseFeed(url);
            
            const isValid = this.validateFeed(feed);
            if (!isValid) {
                throw new Error('Invalid podcast feed');
            }
            
            return feed;
        } catch (error) {
            throw new Error(`Invalid RSS feed: ${error.message}`);
        }
    }
}

module.exports = new RSSParserService();