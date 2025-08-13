/**
 * Wraps async route handlers to automatically catch errors and pass them to Express's error handler
 * @param {Function} fn - The async route handler function
 * @returns {Function} - A new function that handles async/await errors
 */
const asyncHandler = (fn) => {
  return (req, res, next) => {
    return Promise.resolve(fn(req, res, next)).catch(next);
  };
};

module.exports = asyncHandler;
