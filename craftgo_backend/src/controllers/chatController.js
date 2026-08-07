const Chat = require('../models/Chat');
const Message = require('../models/Message');
const User = require('../models/User');
const { Op } = require('sequelize');

exports.getChatsByUser = async (req, res) => {
  try {
    const { userId } = req.params;
    
    const chats = await Chat.findAll({
      where: {
        [Op.or]: [
          { customerId: userId },
          { craftsmanId: userId }
        ]
      },
      include: [
        { model: User, as: 'Customer', attributes: ['id', 'name', 'profileImage'] },
        { model: User, as: 'Craftsman', attributes: ['id', 'name', 'profileImage'] }
      ],
      order: [['updatedAt', 'DESC']]
    });

    res.json(chats);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to fetch chats' });
  }
};

exports.getMessagesByChat = async (req, res) => {
  try {
    const { chatId } = req.params;
    
    const messages = await Message.findAll({
      where: { chatId },
      order: [['createdAt', 'ASC']]
    });

    res.json(messages);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to fetch messages' });
  }
};

exports.createChat = async (req, res) => {
  try {
    const { customerId, craftsmanId } = req.body;
    
    // Check if chat already exists
    let chat = await Chat.findOne({
      where: { customerId, craftsmanId }
    });

    if (!chat) {
      chat = await Chat.create({ customerId, craftsmanId });
    }

    res.status(201).json(chat);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to create chat' });
  }
};