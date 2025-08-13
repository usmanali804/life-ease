const User = require('../models/User');

// Default admin credentials
const DEFAULT_ADMIN_EMAIL = 'admin@lifeease.com';
const DEFAULT_ADMIN_PASSWORD = 'admin123';

/**
 * Middleware to check for default admin and create if not exists
 */
const ensureDefaultAdmin = async (req, res, next) => {
  try {
    // Check if default admin already exists
    const adminExists = await User.findOne({ email: DEFAULT_ADMIN_EMAIL });
    
    if (!adminExists) {
      // Create default admin user
      await User.create({
        username: 'admin',
        email: DEFAULT_ADMIN_EMAIL,
        password: DEFAULT_ADMIN_PASSWORD,
        role: 'admin',
        name: 'System Administrator'
      });
      
      console.log('Default admin user created');
    }
    
    next();
  } catch (error) {
    console.error('Error ensuring default admin:', error);
    next(); // Continue even if there's an error
  }
};

/**
 * Middleware to handle default admin login
 */
const loginAsDefaultAdmin = async (req, res, next) => {
  try {
    const { email, password } = req.body;
    
    // Check if it's the default admin login
    if (email === DEFAULT_ADMIN_EMAIL && password === DEFAULT_ADMIN_PASSWORD) {
      const user = await User.findOne({ email: DEFAULT_ADMIN_EMAIL });
      
      if (!user) {
        return res.status(401).json({ 
          success: false,
          message: 'Invalid credentials' 
        });
      }
      
      // Generate token
      const token = user.getSignedJwtToken();
      
      return res.status(200).json({
        success: true,
        token,
        user: {
          id: user._id,
          username: user.username,
          email: user.email,
          role: user.role,
          name: user.name
        }
      });
    }
    
    next(); // Proceed to normal authentication
  } catch (error) {
    console.error('Default admin login error:', error);
    next(error);
  }
};

module.exports = {
  ensureDefaultAdmin,
  loginAsDefaultAdmin
};
