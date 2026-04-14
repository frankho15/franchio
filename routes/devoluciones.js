const router = require('express').Router();
const Devolucion = require('../models/Devolucion');
const auth = require('../middleware/auth');

router.get('/', auth, async (req, res) => {
  try {
    const devs = await Devolucion.find({ user: req.userId }).sort({ createdAt: -1 });
    res.json(devs);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

router.post('/', auth, async (req, res) => {
  try {
    const dev = await Devolucion.create({ user: req.userId, ...req.body });
    res.status(201).json(dev);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;