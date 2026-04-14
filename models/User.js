const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  name:     { type: String, required: true },
  email:    { type: String, required: true, unique: true },
  password: { type: String, required: true },
  phone:    { type: String, default: '000 000 0000' },
}, { timestamps: true });

module.exports = mongoose.model('User', userSchema);