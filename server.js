const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

app.use('/api/auth',         require('./routes/auth'));
app.use('/api/products',     require('./routes/products'));
app.use('/api/orders',       require('./routes/orders'));
app.use('/api/devoluciones', require('./routes/devoluciones'));

app.get('/', (req, res) => res.json({ message: 'SICABER API ✅' }));

mongoose.connect(process.env.MONGO_URI)
  .then(() => {
    console.log('✅ MongoDB conectado');
    app.listen(process.env.PORT, '0.0.0.0', () =>
      console.log(`🚀 Servidor en http://0.0.0.0:${process.env.PORT}`)
    );
  })
  .catch(err => {
    console.error('❌ Error:', err.message);
    process.exit(1);
  });