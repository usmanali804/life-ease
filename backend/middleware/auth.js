const jwt = require('jsonwebtoken');
const User = require('../models/User');
const bcrypt = require('bcryptjs');

// Default admin credentials
const DEFAULT_ADMIN_EMAIL = 'admin@lifeease.com';
const DEFAULT_ADMIN_PASSWORD = 'admin123';

/**
 * Middleware to protect routes that require authentication
 */
const protect = async (req, res, next) => {
  // Handle default admin login
  if (req.path === '/api/auth/login' && req.method === 'POST') {
    const { email, password } = req.body;
    
    // Check for default admin login
    if (email === DEFAULT_ADMIN_EMAIL && password === DEFAULT_ADMIN_PASSWORD) {
      try {
        // Find the admin user
        const adminUser = await User.findOne({ email: DEFAULT_ADMIN_EMAIL });
        
        if (!adminUser) {
          return res.status(401).json({ 
            success: false,
            message: 'Admin user not found' 
          });
        }
        
        // Generate token
        const token = adminUser.getSignedJwtToken();
        
        // Return token and user info
        return res.status(200).json({
          success: true,
          token,
          user: {
            id: adminUser._id,
            username: adminUser.username,
            email: adminUser.email,
            role: 'admin',
            name: adminUser.name
          }
        });
      } catch (error) {
        console.error('Admin login error:', error);
        return res.status(500).json({ 
          success: false,
          message: 'Server error during admin login' 
        });
      }
    }
  }

  // Normal JWT authentication for other routes
  let token;

  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    try {
      // Get token from header
      token = req.headers.authorization.split(' ')[1];

      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);

      // Get user from the token
      req.user = await User.findById(decoded.id).select('-password');

      if (!req.user) {
        return res.status(401).json({ 
          success: false,
          message: 'User not found' 
        });
      }

      next();
    } catch (error) {
      console.error('Authentication error:', error);
      return res.status(401).json({ 
        success: false,
        message: 'Not authorized',
        error: error.message 
      });
    }
  } else {
    return res.status(401).json({ 
      success: false,
      message: 'Not authorized, no token provided' 
    });
  }
};

/**
 * Middleware to restrict access to admin users only
 */
const admin = (req, res, next) => {
  // Allow access if user is an admin or the default admin
  if (req.user && (req.user.role === 'admin' || 
      req.user.email === DEFAULT_ADMIN_EMAIL)) {
    return next();
  }
  
  res.status(403).json({ 
    success: false,
    message: 'Not authorized to access this resource' 
  });
};

module.exports = { 
  protect, 
  admin 
};