const asyncHandler = require('express-async-handler');
const Task = require('../models/Task');

// @desc    Get all tasks
// @route   GET /api/tasks
// @access  Public
const getTasks = asyncHandler(async (req, res) => {
  const { completed, priority, search, sort } = req.query;
  
  // Build query object
  const query = {};
  
  // Filter by completion status
  if (completed === 'true' || completed === 'false') {
    query.completed = completed === 'true';
  }
  
  // Filter by priority
  if (['low', 'medium', 'high'].includes(priority)) {
    query.priority = priority;
  }
  
  // Search in title or description
  if (search) {
    query.$or = [
      { title: { $regex: search, $options: 'i' } },
      { description: { $regex: search, $options: 'i' } }
    ];
  }
  
  // Build sort object
  let sortBy = { createdAt: -1 }; // Default sort by newest first
  if (sort === 'oldest') {
    sortBy = { createdAt: 1 };
  } else if (sort === 'priority') {
    sortBy = { priority: -1, createdAt: -1 }; // High priority first, then by newest
  }
  
  const tasks = await Task.find(query).sort(sortBy);
  res.status(200).json({
    success: true,
    count: tasks.length,
    data: tasks
  });
});

// @desc    Get a single task
// @route   GET /api/tasks/:id
// @access  Public
const getTask = asyncHandler(async (req, res) => {
  const task = await Task.findById(req.params.id);
  
  if (!task) {
    res.status(404);
    throw new Error('Task not found');
  }
  
  res.status(200).json({
    success: true,
    data: task
  });
});

// @desc    Create a new task
// @route   POST /api/tasks
// @access  Public
const createTask = asyncHandler(async (req, res) => {
  const { title, description, priority } = req.body;
  
  if (!title) {
    res.status(400);
    throw new Error('Title is required');
  }
  
  const task = await Task.create({
    title,
    description: description || '',
    priority: priority || 'medium',
    completed: false
  });
  
  res.status(201).json({
    success: true,
    data: task
  });
});

// @desc    Update a task
// @route   PUT /api/tasks/:id
// @access  Public
const updateTask = asyncHandler(async (req, res) => {
  let task = await Task.findById(req.params.id);
  
  if (!task) {
    res.status(404);
    throw new Error('Task not found');
  }
  
  const { title, description, priority, completed } = req.body;
  
  // Update only the fields that are passed in
  if (title !== undefined) task.title = title;
  if (description !== undefined) task.description = description;
  if (['low', 'medium', 'high'].includes(priority)) task.priority = priority;
  if (completed !== undefined) task.completed = completed;
  
  const updatedTask = await task.save();
  
  res.status(200).json({
    success: true,
    data: updatedTask
  });
});

// @desc    Toggle task completion status
// @route   PATCH /api/tasks/:id/toggle
// @access  Public
const toggleTask = asyncHandler(async (req, res) => {
  const task = await Task.findById(req.params.id);
  
  if (!task) {
    res.status(404);
    throw new Error('Task not found');
  }
  
  task.completed = !task.completed;
  const updatedTask = await task.save();
  
  res.status(200).json({
    success: true,
    data: updatedTask
  });
});

// @desc    Delete a task
// @route   DELETE /api/tasks/:id
// @access  Public
const deleteTask = asyncHandler(async (req, res) => {
  const task = await Task.findById(req.params.id);
  
  if (!task) {
    res.status(404);
    throw new Error('Task not found');
  }
  
  await Task.deleteOne({ _id: task._id });
  
  res.status(200).json({
    success: true,
    data: {}
  });
});

// @desc    Get task statistics
// @route   GET /api/tasks/stats
// @access  Public
const getTaskStats = asyncHandler(async (req, res) => {
  const stats = await Task.aggregate([
    {
      $group: {
        _id: '$completed',
        count: { $sum: 1 },
        avgPriority: { $avg: { $switch: {
          branches: [
            { case: { $eq: ['$priority', 'high'] }, then: 3 },
            { case: { $eq: ['$priority', 'medium'] }, then: 2 },
            { case: { $eq: ['$priority', 'low'] }, then: 1 }
          ],
          default: 2
        }}}
      }
    },
    {
      $group: {
        _id: null,
        total: { $sum: '$count' },
        completed: {
          $sum: {
            $cond: [{ $eq: ['$_id', true] }, '$count', 0]
          }
        },
        stats: { $push: '$$ROOT' }
      }
    },
    {
      $addFields: {
        pending: { $subtract: ['$total', '$completed'] },
        completionPercentage: {
          $multiply: [
            { $cond: [{ $eq: ['$total', 0] }, 0, { $divide: ['$completed', '$total'] }] },
            100
          ]
        }
      }
    },
    {
      $project: {
        _id: 0,
        total: 1,
        completed: 1,
        pending: 1,
        completionPercentage: { $round: ['$completionPercentage', 2] },
        stats: 1
      }
    }
  ]);
  
  res.status(200).json({
    success: true,
    data: stats[0] || {
      total: 0,
      completed: 0,
      pending: 0,
      completionPercentage: 0,
      stats: []
    }
  });
});

module.exports = {
  getTasks,
  getTask,
  createTask,
  updateTask,
  toggleTask,
  deleteTask,
  getTaskStats
};
