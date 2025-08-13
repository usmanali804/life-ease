const mongoose = require('mongoose');

const ocrDataSchema = new mongoose.Schema({
    imageName: {
        type: String,
        required: true,
        unique: true
    },
    imagePath: {
        type: String,
        required: true
    },
    extractedData: {
        type: Object,
        required: true
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('OcrData', ocrDataSchema);
