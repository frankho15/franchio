const mongoose = require('mongoose');

const devolucionSchema = new mongoose.Schema({
  user:        { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  motivo:      { type: String },
  descripcion: { type: String },
  estado:      { type: String, default: 'pendiente' },
}, { timestamps: true });

module.exports = mongoose.model('Devolucion', devolucionSchema);