# Phase 2: Create Podcast Model

## Steps
1. Create a new file `podcast_flutter/lib/models/podcast.dart`.
2. Define the `Podcast` class with properties: `id` (int), `title` (String), `author` (String), `imageUrl` (String), `episodeCount` (int).
3. Add a `Podcast.fromJson(Map<String, dynamic> json)` factory constructor to parse the backend response securely (providing defaults for null values).
