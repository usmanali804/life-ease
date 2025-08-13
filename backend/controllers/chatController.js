const OpenAI = require('openai');
require('dotenv').config();

console.log('Initializing OpenAI...');
console.log('API Key present:', !!process.env.OPENAI_API_KEY);

// Verify required environment variables
if (!process.env.OPENAI_API_KEY) {
  console.error('ERROR: OPENAI_API_KEY is not set in environment variables');
  process.exit(1);
}

// Initialize the OpenAI client
const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY
});

// Store chat sessions in memory (in production, consider using Redis or similar)
const chatSessions = new Map(); // sessionId → chat history

// Maximum number of chat turns to keep in history
const MAX_HISTORY_LENGTH = 10; // Reduced to manage token usage

/**
 * @desc    Generate a response using OpenAI's API
 * @route   POST /api/chat
 * @access  Public
 */
const generateResponse = async (req, res) => {
    try {
        const { message } = req.body;
        const sessionId = req.headers['x-session-id'] || req.ip;
        
        if (!message) {
            console.error('No message in request');
            return res.status(400).json({
                success: false,
                message: 'Message is required',
            });
        }

        // Get or create chat session
        if (!chatSessions.has(sessionId)) {
            chatSessions.set(sessionId, {
                messages: [{
                    role: 'system',
                    content: 'You are a helpful assistant.'
                }]
            });
        }

        const chatSession = chatSessions.get(sessionId);
        
        // Add user message to history
        chatSession.messages.push({
            role: 'user',
            content: message
        });

        // Ensure we don't exceed max history length
        if (chatSession.messages.length > MAX_HISTORY_LENGTH * 2 + 1) {
            // Keep the system message and remove the oldest user/assistant pair
            const systemMessage = chatSession.messages[0];
            chatSession.messages = [systemMessage, ...chatSession.messages.slice(-(MAX_HISTORY_LENGTH * 2))];
        }

        // Get the chat completion from OpenAI
        const completion = await openai.chat.completions.create({
            model: process.env.OPENAI_MODEL || 'gpt-3.5-turbo',
            messages: chatSession.messages,
            temperature: 0.7,
            max_tokens: 1000
        });

        const text = completion.choices[0].message.content;
        
        // Add assistant's response to history
        chatSession.messages.push({
            role: 'assistant',
            content: text
        });

        res.status(200).json({
            success: true,
            response: text
        });
    } catch (error) {
        console.error('Error generating response:', {
            error: error.message,
            stack: error.stack,
            name: error.name,
        });
        
        let statusCode = 500;
        let errorMessage = 'Error generating response';
        
        if (error.message.includes('Incorrect API key') || 
            error.message.includes('invalid_api_key')) {
            statusCode = 401;
            errorMessage = 'Invalid API key. Please check your OpenAI API key.';
        } else if (error.message.includes('quota') || 
                  error.message.includes('rate limit')) {
            statusCode = 429;
            errorMessage = 'API rate limit exceeded. Please try again later.';
        } else if (error.message.includes('model') || 
                  error.message.includes('not found')) {
            statusCode = 400;
            errorMessage = 'Invalid model specified';
        } else if (error.message.includes('context_length_exceeded')) {
            statusCode = 400;
            errorMessage = 'Conversation too long. Please start a new conversation.';
        }
        
        res.status(statusCode).json({
            success: false,
            message: errorMessage,
            ...(process.env.NODE_ENV === 'development' && {
                error: error.message,
                stack: error.stack
            })
        });
    }
};

module.exports = {
    generateResponse,
};
