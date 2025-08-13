const express = require('express');
const router = express.Router();
const rateLimit = require('express-rate-limit');
const { generateResponse } = require('../controllers/chatController');

// Rate limiting configuration
const chatLimiter = rateLimit({
    windowMs: 60 * 1000, // 1 minute
    max: 20, // Limit each IP to 20 requests per windowMs
    message: {
        success: false,
        message: 'Too many requests, please try again later.'
    },
    standardHeaders: true, // Return rate limit info in the `RateLimit-*` headers
    legacyHeaders: false, // Disable the `X-RateLimit-*` headers
});

// Apply rate limiting to the chat endpoint
router.post('/', chatLimiter, generateResponse);

module.exports = router;
