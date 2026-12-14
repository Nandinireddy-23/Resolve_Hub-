
const express = require("express");
const { authenticate } = require("../../middleware/authenticate");
const { getPool } = require("../../config/database");

const router = express.Router();

// Register the authenticated Firebase customer in MySQL
router.post("/provision", authenticate, async (req, res, next) => {
  try {
    const { full_name, phone } = req.body;

    if (
      typeof full_name !== "string" ||
      !full_name.trim() ||
      full_name.trim().length > 100
    ) {
      return res.status(400).json({
        success: false,
        message: "A valid full name is required."
      });
    }

    const email = req.auth.email;

    if (!email) {
      return res.status(400).json({
        success: false,
        message: "Your Firebase account must have an email address."
      });
    }

    if (
      phone !== undefined &&
      phone !== null &&
      (typeof phone !== "string" || phone.length > 20)
    ) {
      return res.status(400).json({
        success: false,
        message: "Invalid phone number."
      });
    }

    // Check whether this Firebase account already exists
    const [existing] = await getPool().execute(
      `SELECT id, full_name, email, phone, platform_role,
              account_status, created_at
       FROM users
       WHERE firebase_uid = ?
       LIMIT 1`,
      [req.auth.firebaseUid]
    );

    if (existing.length) {
      if (existing[0].account_status !== "active") {
        return res.status(403).json({
          success: false,
          message: "This account is not active."
        });
      }

      return res.status(200).json({
        success: true,
        message: "Customer account already exists.",
        user: existing[0]
      });
    }

    // Create a customer record.
    // The customer cannot choose their own platform role.
    const [result] = await getPool().execute(
      `INSERT INTO users
       (firebase_uid, full_name, email, phone, platform_role, account_status)
       VALUES (?, ?, ?, ?, 'complainant', 'active')`,
      [
        req.auth.firebaseUid,
        full_name.trim(),
        email,
        phone || null
      ]
    );

    const [rows] = await getPool().execute(
      `SELECT id, full_name, email, phone, platform_role,
              account_status, created_at
       FROM users
       WHERE id = ?
       LIMIT 1`,
      [result.insertId]
    );

    return res.status(201).json({
      success: true,
      message: "Customer account created successfully.",
      user: rows[0]
    });

  } catch (error) {
    if (error.code === "ER_DUP_ENTRY") {
      return res.status(409).json({
        success: false,
        message: "An account with this email or Firebase ID already exists."
      });
    }

    next(error);
  }
});

// Get the logged-in customer's profile
router.get("/me", authenticate, async (req, res, next) => {
  try {
    const [rows] = await getPool().execute(
      `SELECT id, firebase_uid, full_name, email, phone, platform_role,
              account_status, created_at
       FROM users
       WHERE firebase_uid = ?
       LIMIT 1`,
      [req.auth.firebaseUid]
    );

    if (!rows.length) {
      return res.status(404).json({
        success: false,
        message: "Your account has not been provisioned in ResolveHub yet."
      });
    }

    if (rows[0].account_status !== "active") {
      return res.status(403).json({
        success: false,
        message: "This account is not active."
      });
    }

    return res.json({ success: true, user: rows[0] });
  } catch (error) {
    next(error);
  }
});

module.exports = router;
