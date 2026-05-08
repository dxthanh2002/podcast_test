const express = require('express');
const helmet = require('helmet');
const authRoutes = require('./routes/auth.routes');
const podcastRoutes = require('./routes/podcasts.routes');
const episodeRoutes = require('./routes/episodes.routes');

const { connectDb } = require('./config/database');

const app = express();

app.use(express.json());
app.use(helmet());

app.use('/api/auth', authRoutes);
app.use('/api/podcasts', podcastRoutes);
app.use('/api/episodes', episodeRoutes);

const PORT = process.env.PORT || 3000;

async function start() {
    try {
        await connectDb();
        // await connectRedis();

        app.listen(PORT, '0.0.0.0', () => {
            console.log(`API is running on port ${PORT}`);
        });
    } catch (error) {
        console.log('Failed to start:', error);
        process.exit(1);
    }
}
//app.listen(PORT, () => {
start();