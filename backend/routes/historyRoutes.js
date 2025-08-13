const express = require('express');
const router = express.Router();
const History = require('../models/History');
const { protect } = require('../middleware/auth');

// @route   GET /api/history
// @desc    Get all history items for the authenticated user
// @access  Private
router.get('/', protect, async (req, res) => {
  try {
    const { page = 1, limit = 20, type } = req.query;
    const query = { userId: req.user.id };
    
    if (type) {
      query.type = type;
    }

    const historyItems = await History.find(query)
      .sort({ timestamp: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .exec();

    const count = await History.countDocuments(query);

    res.json({
      items: historyItems,
      totalPages: Math.ceil(count / limit),
      currentPage: page,
      totalItems: count
    });
  } catch (err) {
    console.error('Error fetching history:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   POST /api/history
// @desc    Add a new history item
// @access  Private
router.post('/', protect, async (req, res) => {
  try {
    const { type, content, language, filename } = req.body;
    
    const newItem = new History({
      type,
      content,
      language,
      filename,
      userId: req.user.id
    });

    const savedItem = await newItem.save();
    res.status(201).json(savedItem);
  } catch (err) {
    console.error('Error adding history item:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   PUT /api/history/:id
// @desc    Update a history item
// @access  Private
router.put('/:id', protect, async (req, res) => {
  try {
    const { content, language } = req.body;
    
    const item = await History.findOneAndUpdate(
      { _id: req.params.id, userId: req.user.id },
      { $set: { content, language } },
      { new: true }
    );

    if (!item) {
      return res.status(404).json({ message: 'History item not found' });
    }

    res.json(item);
  } catch (err) {
    console.error('Error updating history item:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   DELETE /api/history/:id
// @desc    Delete a history item
// @access  Private
router.delete('/:id', protect, async (req, res) => {
  try {
    const item = await History.findOneAndDelete({
      _id: req.params.id,
      userId: req.user.id
    });

    if (!item) {
      return res.status(404).json({ message: 'History item not found' });
    }

    res.json({ message: 'History item removed' });
  } catch (err) {
    console.error('Error deleting history item:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   DELETE /api/history
// @desc    Delete all history items for the user
// @access  Private
router.delete('/', protect, async (req, res) => {
  try {
    await History.deleteMany({ userId: req.user.id });
    res.json({ message: 'All history items removed' });
  } catch (err) {
    console.error('Error clearing history:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
