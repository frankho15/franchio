const mongoose = require('mongoose');

const orderLineSchema = new mongoose.Schema({
  productName: { type: String },
  imageUrl:    { type: String },
  quantity:    { type: Number },
  price:       { type: Number },
});

const orderSchema = new mongoose.Schema({
  user:   { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  lines:  [orderLineSchema],
  status: { type: String, enum: ['pendiente','enProceso','entregado','cancelado'], default: 'pendiente' },
}, { timestamps: true });

module.exports = mongoose.model('Order', orderSchema);