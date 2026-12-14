const express = require("express");
const { checkDatabase } = require("../../config/database");

const router = express.Router();

router.get("/", async (req, res, next) => {
  try {
    await checkDatabase();
    res.json({
      success: true,
      service: "ResolveHub API",
      status: "healthy",
      database: "connected",
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    error.statusCode = 503;
    next(error);
  }
});

module.exports = router;
