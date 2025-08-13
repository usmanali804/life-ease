const express = require('express');
const router = express.Router();
const { body } = require('express-validator');
const jwt = require('jsonwebtoken');
const path = require('path');
const fs = require('fs');
const User = require('../models/User');
const { protect, admin } = require('../middleware/auth');
const validate = require('../middleware/validate');
const upload = require('../middleware/upload');

// Validation rules
const registerValidation = [
  body('username')
    .trim()
    .isLength({ min: 3 })
    .withMessage('Username must be at least 3 characters long'),
  body('email')
    .isEmail()
    .withMessage('Please enter a valid email'),
  body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters long')
];

const loginValidation = [
  body('email').isEmail().withMessage('Please enter a valid email'),
  body('password').notEmpty().withMessage('Password is required')
];

// @desc    Register a new user
// @route   POST /api/users/register
// @access  Public
router.post('/register', registerValidation, validate, async (req, res) => {
  try {
    const { username, email, password } = req.body;

    // Check if user exists
    const userExists = await User.findOne({ email });
    if (userExists) {
      return res.status(400).json({ message: 'User already exists' });
    }

    // Create user
    const user = await User.create({
      username,
      email,
      password
    });

    // Generate token
    const token = user.getSignedJwtToken();
    
    // Convert to plain object and add profile image URL if it exists
    const userObj = user.toObject();
    if (userObj.profileImage) {
      userObj.profileImage = `${req.protocol}://${req.get('host')}${userObj.profileImage}`;
    }

    res.status(201).json({
      _id: user._id,
      username: user.username,
      email: user.email,
      role: user.role,
      profileImage: userObj.profileImage || null,
      token
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// @desc    Login user
// @route   POST /api/users/login
// @access  Public
router.post('/login', loginValidation, validate, async (req, res) => {
  try {
    const { email, password } = req.body;

    // Check for user
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    // Check if password matches
    const isMatch = await user.matchPassword(password);
    if (!isMatch) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    // Generate token
    const token = user.getSignedJwtToken();
    
    // Construct user object with profile image URL if it exists
    const userObj = user.toObject();
    if (userObj.profileImage) {
      userObj.profileImage = `${req.protocol}://${req.get('host')}${userObj.profileImage}`;
    }

    res.json({
      _id: user._id,
      username: user.username,
      email: user.email,
      role: user.role,
      profileImage: userObj.profileImage || null,
      token
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// @desc    Get current user profile
// @route   GET /api/users/profile
// @access  Private
router.get('/profile', protect, async (req, res) => {
  try {
    const user = await User.findById(req.user._id).select('-password');
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Convert Mongoose document to plain JavaScript object
    const userObject = user.toObject();
    
    // Construct full image URL if profile image exists
    if (userObject.profileImage) {
      // If it's already a full URL, use it as is
      if (!userObject.profileImage.startsWith('http')) {
        userObject.profileImage = `${req.protocol}://${req.get('host')}${userObject.profileImage}`;
      }
    }

    res.json({
      _id: user._id,
      name: user.name,
      username: user.username,
      email: user.email,
      role: user.role,
      profileImage: userObject.profileImage || null,
      createdAt: user.createdAt
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ message: error.message });
  }
});

// @desc    Logout user / clear cookie
// @route   POST /api/users/logout
// @access  Private
router.post('/logout', protect, (req, res) => {
  // Clear the JWT cookie
  res.cookie('jwt', '', {
    httpOnly: true,
    expires: new Date(0)
  });
  
  res.status(200).json({ message: 'Logged out successfully' });
});

// @desc    Update user profile
// @route   PUT /api/users/profile
// @access  Private
router.put('/profile', protect, async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Update basic fields
    user.name = req.body.name || user.name;
    user.username = req.body.username || user.username;
    user.email = req.body.email || user.email;
    
    // Only update password if provided
    if (req.body.password) {
      user.password = req.body.password;
    }

    const updatedUser = await user.save();

    res.json({
      _id: updatedUser._id,
      name: updatedUser.name,
      username: updatedUser.username,
      email: updatedUser.email,
      role: updatedUser.role,
      profileImage: updatedUser.profileImage
    });
  } catch (error) {
    console.error('Profile update error:', error);
    res.status(500).json({ message: error.message });
  }
});

// @desc    Upload profile image
// @route   POST /api/users/profile/image
// @access  Private
router.post('/profile/image', protect, (req, res, next) => {
  // Use the upload middleware
  upload.single('image')(req, res, async (err) => {
    try {
      if (err) {
        console.error('Multer error:', err);
        return res.status(400).json({ 
          success: false,
          message: 'File upload failed',
          error: err.message 
        });
      }

      if (!req.file) {
        return res.status(400).json({ 
          success: false,
          message: 'No file uploaded or file type not allowed' 
        });
      }

      console.log('Uploaded file:', req.file);
      
      const user = await User.findById(req.user.id);
      if (!user) {
        // Clean up the uploaded file if user not found
        fs.unlinkSync(req.file.path);
        return res.status(404).json({ 
          success: false,
          message: 'User not found' 
        });
      }

      // Delete old image if exists
      if (user.profileImage) {
        const oldImagePath = path.join(__dirname, '..', 'public', 'uploads', path.basename(user.profileImage));
        console.log('Attempting to delete old image at:', oldImagePath);
        if (fs.existsSync(oldImagePath)) {
          fs.unlinkSync(oldImagePath);
          console.log('Old image deleted successfully');
        }
      }

      // Update user's profile image path
      const imagePath = '/uploads/' + req.file.filename;
      user.profileImage = imagePath;
      await user.save();

      // Return the full URL for the profile image
      const fullImageUrl = `${req.protocol}://${req.get('host')}${imagePath}`;
      
      console.log('Profile image uploaded to:', req.file.path);
      console.log('Serving from URL:', fullImageUrl);
      
      res.json({
        success: true,
        message: 'Image uploaded successfully',
        profileImage: fullImageUrl
      });
    } catch (error) {
      console.error('Error in profile image upload:', error);
      // Clean up the uploaded file in case of error
      if (req.file && req.file.path) {
        try {
          fs.unlinkSync(req.file.path);
        } catch (unlinkError) {
          console.error('Error cleaning up file:', unlinkError);
        }
      }
      res.status(500).json({ 
        success: false,
        message: 'Server error during image upload',
        error: error.message 
      });
    }
  });
});

// @desc    Get all users
// @route   GET /api/users
// @access  Private/Admin
router.get('/', protect, admin, async (req, res) => {
  try {
    const users = await User.find({}).select('-password');
    res.json(users);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Mock user data
const users = [
  {
    id: 1,
    username: 'test_user',
    email: 'test@example.com'
  }
];

// Get all users
router.get('/', (req, res) => {
  res.json(users);
});

// Get user by id
router.get('/:id', (req, res) => {
  const user = users.find(u => u.id === parseInt(req.params.id));
  if (!user) {
    return res.status(404).json({ message: 'User not found' });
  }
  res.json(user);
});

// Create new user
router.post('/', (req, res) => {
  const { username, email } = req.body;
  const newUser = {
    id: users.length + 1,
    username,
    email
  };
  users.push(newUser);
  res.status(201).json(newUser);
});

module.exports = router; 