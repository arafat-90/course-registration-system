// server.js
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const db = require('./config/db');
const { authenticateToken } = require('./middleware/auth');

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// Public routes (no login required). Departments are non-sensitive reference
// data needed to render the sign-up form's department dropdown before login.
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/departments', require('./routes/departmentRoutes'));

// Everything below this line requires a valid login (Authorization: Bearer <token>)
app.use('/api/profile', authenticateToken, require('./routes/profileRoutes'));
app.use('/api/students', authenticateToken, require('./routes/studentRoutes'));
app.use('/api/faculty', authenticateToken, require('./routes/facultyRoutes'));
app.use('/api/courses', authenticateToken, require('./routes/courseRoutes'));
app.use('/api/classes', authenticateToken, require('./routes/courseClassRoutes'));
app.use('/api/registrations', authenticateToken, require('./routes/registrationRoutes'));
app.use('/api/reports', authenticateToken, require('./routes/reportRoutes'));

// Health check
app.get('/api/health', async (req, res) => {
    try {
        await db.execute('SELECT 1 FROM DUAL');
        res.json({ status: 'ok', db: 'connected' });
    } catch (err) {
        res.status(500).json({ status: 'error', message: err.message });
    }
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({ message: 'Route not found' });
});

// Global error handler
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ message: 'Internal server error' });
});

// Start server after Oracle pool is ready
async function start() {
    try {
        await db.initPool();
        app.listen(PORT, () => {
            console.log(`Server running on http://localhost:${PORT}`);
        });
    } catch (err) {
        console.error('Failed to start server:', err.message);
        process.exit(1);
    }
}

// Graceful shutdown
process.on('SIGTERM', async () => {
    await db.closePool();
    process.exit(0);
});
process.on('SIGINT', async () => {
    await db.closePool();
    process.exit(0);
});

start();
