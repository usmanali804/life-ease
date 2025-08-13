const express = require('express');
const router = express.Router();
const upload = require('../middleware/upload');
const ocrController = require('../controllers/ocrController');

// Routes
router.post('/upload', upload.single('image'), ocrController.uploadImage);
router.get('/data', ocrController.getOcrData);

module.exports = router;
