const mongoose = require('mongoose');
const User = require('../models/User');
const bcrypt = require('bcryptjs');

// Default admin credentials
const DEFAULT_ADMIN_EMAIL = 'admin@lifeease.com';
const DEFAULT_ADMIN_PASSWORD = 'admin123';

const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI, {
      // These options are no longer needed in Mongoose 6+
      // useNewUrlParser: true,
      // useUnifiedTopology: true,
    });

    console.log(`MongoDB Connected: ${conn.connection.host}`);
    
    // Ensure default admin exists
    await ensureDefaultAdmin();
    
    return conn;
  } catch (error) {
    console.error(`Error: ${error.message}`);
    process.exit(1);
  }
};

/**
 * Ensures that a default admin user exists in the database
 */
async function ensureDefaultAdmin() {
  try {
    // Check if default admin already exists
    const adminExists = await User.findOne({ email: DEFAULT_ADMIN_EMAIL });
    
    if (!adminExists) {
      // Create default admin user
      const salt = await bcrypt.genSalt(10);
      const hashedPassword = await bcrypt.hash(DEFAULT_ADMIN_PASSWORD, salt);
      
      await User.create({
        username: 'admin',
        email: DEFAULT_ADMIN_EMAIL,
        password: hashedPassword,
        role: 'admin',
        name: 'System Administrator'
      });
      
      console.log('Default admin user created');
    } else {
      console.log('Default admin already exists');
    }
  } catch (error) {
    console.error('Error ensuring default admin:', error);
  }
}

module.exports = connectDB;