const rssParser = require('./rssParser.service');
const podcastRepository = require('../repositories/podcast.repository');
const episodeRepository = require('../repositories/episode.repository');

class CrawlerService {
    async savePodcast(feedUrl) {
        try {
            console.log(`Crawling: ${feedUrl}`);
            
            // Parse RSS feed
            const podcastData = await rssParser.extractFeed(feedUrl);
            
            // Save podcast to database
            const podcastId = await podcastRepository.createOrUpdate(podcastData);
            
            // Save episodes
            for (const episode of podcastData.episodes) {
                if (episode.audio_url) { // Only save episodes with audio
                    await episodeRepository.createOrUpdate(podcastId, episode);
                }
            }
            
            // Update episode count
            await podcastRepository.updateEpisodeCount(podcastId);
            
            console.log(`Successfully crawled: ${podcastData.title} (${podcastData.episodes.length} episodes)`);
            
            return {
                success: true,
                podcastId,
                title: podcastData.title,
                episodeCount: podcastData.episodes.length
            };
        } catch (error) {
            console.error(`Failed to crawl ${feedUrl}:`, error);
            return {
                success: false,
                feedUrl,
                error: error.message
            };
        }
    }

    // not use atm
        
    async crawlMultiplePodcasts(feedUrls) {
        const results = [];
        for (const feedUrl of feedUrls) {
            try {
                const result = await this.savePodcast(feedUrl);
                results.push(result);
                
                // Add delay to avoid rate limiting
                await new Promise(resolve => setTimeout(resolve, 2000));
            } catch (error) {
                results.push({
                    success: false,
                    feedUrl,
                    error: error.message
                });
            }
        }
        
        return results;
    }
    
    async updatePodcasts(hours) {
        const podcasts = await podcastRepository.findNeedingUpdate(hours);
        
        console.log(`Found ${podcasts.length} podcasts to update`);
        
        for (const podcast of podcasts) {
            await this.savePodcast(podcast.feed_url);
            
            // Add delay
            await new Promise(resolve => setTimeout(resolve, 2000));
        }
        
        return podcasts.length;
    }
}

module.exports = new CrawlerService();