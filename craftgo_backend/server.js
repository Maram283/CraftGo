const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const sequelize = require('./src/config/database');
const swaggerUi = require('swagger-ui-express');
const swaggerJsdoc = require('swagger-jsdoc');
const http = require('http');
const {
  Server
} = require('socket.io');

// Models
const User = require('./src/models/User');
const Exhibition = require('./src/models/Exhibition');
const ExhibitionCraftsman = require('./src/models/ExhibitionCraftsman');
const Product = require('./src/models/Product');
const Order = require('./src/models/Order');
const Chat = require('./src/models/Chat');
const Message = require('./src/models/Message');
const UserInteraction = require('./src/models/UserInteraction');
const Role = require('./src/models/Role');
const UserRole = require('./src/models/UserRole');
const ArtisanProfile = require('./src/models/ArtisanProfile');
const PortfolioItem = require('./src/models/PortfolioItem');
const Review = require('./src/models/Review');
const DeliveryProfile = require('./src/models/DeliveryProfile');
const DeliveryVehicle = require('./src/models/DeliveryVehicle');
const DeliveryIssue = require('./src/models/DeliveryIssue');
const FavoriteArtisan = require('./src/models/FavoriteArtisan');
const ExhibitionDayAttendance = require('./src/models/ExhibitionDayAttendance');
const adminRoutes = require('./src/routes/adminRoutes');
const uploadRoutes = require('./src/routes/uploadRoutes');
const deliveryRoutes = require('./src/routes/deliveryRoutes');

// Load env vars
dotenv.config();

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

// Middlewares
app.use(cors());
app.use(express.json());

// Serve static uploads directory
const path = require('path');
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Swagger Setup
const swaggerOptions = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'CraftGo API',
      version: '1.0.0',
      description: 'API Documentation for CraftGo Backend',
    },
    servers: [{
      url: 'http://localhost:5000'
    }]
  },
  apis: ['./src/routes/*.js'],
};
const swaggerDocs = swaggerJsdoc(swaggerOptions);
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerDocs));

// Routes
const authRoutes = require('./src/routes/authRoutes');
const exhibitionRoutes = require('./src/routes/exhibitionRoutes');
const aiRoutes = require('./src/routes/aiRoutes');
const productRoutes = require('./src/routes/productRoutes');
const orderRoutes = require('./src/routes/orderRoutes');
const chatRoutes = require('./src/routes/chatRoutes');
const interactionRoutes = require('./src/routes/interactionRoutes');
const craftsmanRoutes = require('./src/routes/craftsmanRoutes');

app.use('/api/auth', authRoutes);
app.use('/api/exhibitions', exhibitionRoutes);
app.use('/api/ai', aiRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/chats', chatRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/upload', uploadRoutes);
app.use('/api/interactions', interactionRoutes);
app.use('/api/delivery', deliveryRoutes);
app.use('/api/craftsman', (req, res, next) => {
  console.log(`${req.method} ${req.originalUrl}`);
  next();
});
app.use('/api/craftsman', craftsmanRoutes);
app.use('/api/artisan', require('./src/routes/artisanRoutes'));

// Socket.io Real-time Chat
io.on('connection', (socket) => {
  console.log('New client connected:', socket.id);

  // User joins a specific chat room
  socket.on('joinChat', (chatId) => {
    socket.join(chatId);
    console.log(`User joined chat ${chatId}`);
  });

  // User sends a message
  socket.on('sendMessage', async (data) => {
    try {
      const {
        chatId,
        senderId,
        content
      } = data;

      // Save message to database
      const newMessage = await Message.create({
        chatId,
        senderId,
        content
      });

      // Update last message in Chat
      await Chat.update({
        lastMessage: content
      }, {
        where: {
          id: chatId
        }
      });

      // Broadcast to others in the same chat room
      io.to(chatId).emit('receiveMessage', newMessage);
    } catch (err) {
      console.error('Error sending message:', err);
    }
  });

  socket.on('disconnect', () => {
    console.log('Client disconnected:', socket.id);
  });
});

// Basic Route
app.get('/', (req, res) => {
  res.json({
    message: 'Welcome to CraftGo API. Go to /api-docs for documentation.'
  });
});

const PORT = process.env.PORT || 5000;

// ── Associations ──────────────────────────────────────────────
User.belongsToMany(Role, {
  through: UserRole,
  foreignKey: 'userId'
});
Role.belongsToMany(User, {
  through: UserRole,
  foreignKey: 'roleId'
});

// Sync Database and Start Server (use server.listen instead of app.listen for socket.io)
sequelize.sync().then(() => {
  console.log('Database synced');
  server.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
}).catch(err => {
  console.error('Failed to sync db:', err);
});