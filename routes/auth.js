const express = require('express');
const router  = express.Router();
const bcrypt  = require('bcryptjs');
const jwt     = require('jsonwebtoken');
const User    = require('../models/User');

router.post('/register', async (req, res) => {
  try {
    const { name, email, password } = req.body;
    if (!name || !email || !password)
      return res.status(400).json({ message: 'Todos los campos son requeridos' });

    const existing = await User.findOne({ email: email.toLowerCase().trim() });
    if (existing)
      return res.status(409).json({ message: 'Ya existe una cuenta con ese correo' });

    const hashed = await bcrypt.hash(password, 10);
    const user   = await User.create({
      name:     name.trim(),
      email:    email.toLowerCase().trim(),
      password: hashed,
      phone:    req.body.phone || '',
    });

    const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });
    return res.status(201).json({ token, user: { name: user.name, email: user.email, phone: user.phone } });
  } catch (error) {
    console.error('register error:', error);
    return res.status(500).json({ message: 'Error interno del servidor' });
  }
});

router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ message: 'Correo y contraseña son requeridos' });

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (!user)
      return res.status(401).json({ message: 'Correo o contraseña incorrectos' });

    const match = await bcrypt.compare(password, user.password);
    if (!match)
      return res.status(401).json({ message: 'Correo o contraseña incorrectos' });

    const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });
    return res.status(200).json({ token, user: { name: user.name, email: user.email, phone: user.phone || '' } });
  } catch (error) {
    console.error('login error:', error);
    return res.status(500).json({ message: 'Error interno del servidor' });
  }
});

router.post('/reset-password', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ message: 'Correo y contraseña son requeridos' });

    if (password.length < 6)
      return res.status(400).json({ message: 'La contraseña debe tener mínimo 6 caracteres' });

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (!user)
      return res.status(404).json({ message: 'No existe una cuenta con ese correo' });

    const usesBcrypt = user.password && (user.password.startsWith('$2b$') || user.password.startsWith('$2a$'));
    user.password = usesBcrypt ? await bcrypt.hash(password, 10) : password;
    await user.save();

    return res.status(200).json({ message: 'Contraseña actualizada correctamente' });
  } catch (error) {
    console.error('reset-password error:', error);
    return res.status(500).json({ message: 'Error interno del servidor' });
  }
});

module.exports = router;