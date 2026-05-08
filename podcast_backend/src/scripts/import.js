const crawlerService = require('../api/services/crawler.service');
const fs = require('fs');
const path = require('path');

async function importFromFile(filePath) {
    try {
        const data = fs.readFileSync(filePath, 'utf8');
        const feedUrls = data.split('\n')
            .map(line => line.trim())
            .filter(line => line && !line.startsWith('#')); // Skip empty lines and comments
        
        console.log(`Found ${feedUrls.length} feeds to import`);
        
        const results = await crawlerService.crawlMultiplePodcasts(feedUrls);
        
        // Summarize results
        const successful = results.filter(r => r.success).length;
        const failed = results.filter(r => !r.success).length;
        
        console.log('\n=== Import Summary ===');
        console.log(`Total: ${results.length}`);
        console.log(`Successful: ${successful}`);
        console.log(`Failed: ${failed}`);
        
        // Show failed feeds
        if (failed > 0) {
            console.log('\nFailed feeds:');
            results.filter(r => !r.success).forEach(r => {
                console.log(`- ${r.feedUrl}: ${r.error}`);
            });
        }
    } catch (error) {
        console.error('Import failed:', error);
    }
}

// Run if called directly
if (require.main === module) {
    const filePath = process.argv[2];
    if (!filePath) {
        console.error('Please provide a file path');
        console.log('Usage: node import-podcasts.js <file.txt>');
        process.exit(1);
    }
    
    importFromFile(path.resolve(filePath));
}

module.exports = { importFromFile };