const express = require('express');
const router = express.Router();
const authService = require('../services/auth.service');

router.post('/login', async (req, res) => {
    const { device_id } = req.body;
    
    if (!device_id) {
        return res.status(400).json({ 
            success: false, 
            error: 'device_id is required' 
        });
    }
    
    const result = await authService.authenticate(device_id);
    
    if (result.success) {
        res.json(result);
    } else {
        res.status(500).json(result);
    }
});

module.exports = router;