const mongoose = require('mongoose');

const historyItemSchema = new mongoose.Schema({
  type: {
    type: String,
    required: true,
    enum: ['ocr', 'speech', 'translation', 'other']
  },
  content: {
    type: String,
    required: true
  },
  timestamp: {
    type: Date,
    default: Date.now
  },
  language: {
    type: String,
    default: 'en'
  },
  filename: {
    type: String,
    required: false
  },
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: false
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Index for faster querying
historyItemSchema.index({ userId: 1, timestamp: -1 });
historyItemSchema.index({ type: 1 });

const History = mongoose.model('History', historyItemSchema);

module.exports = History;
