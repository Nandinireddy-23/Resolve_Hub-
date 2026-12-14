
const express = require("express");
const { authenticate } = require("../../middleware/authenticate");
const { getPool } = require("../../config/database");

const router = express.Router();

// Submit a new complaint
router.post("/", authenticate, async (req, res, next) => {
  try {
    const { title, description, organization_id, department_id, category } = req.body;

    // Validate required fields
    if (!title || !description || !organization_id) {
      return res.status(400).json({
        success: false,
        message: "Title, description and organization are required."
      });
    }

    // Find the logged-in user
    const [users] = await getPool().execute(
      `SELECT id FROM users
       WHERE firebase_uid = ? AND account_status = 'active'
       LIMIT 1`,
      [req.auth.firebaseUid]
    );

    if (!users.length) {
      return res.status(403).json({
        success: false,
        message: "Your ResolveHub account is not active or does not exist."
      });
    }

    const referenceNumber =
      "RH-" + Date.now().toString();

    // Insert complaint
    const [result] = await getPool().execute(
      `INSERT INTO complaints
       (reference_number, organization_id, department_id,
        submitted_by, title, description, category)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        referenceNumber,
        organization_id,
        department_id || null,
        users[0].id,
        title.trim(),
        description.trim(),
        category || null
      ]
    );

    return res.status(201).json({
      success: true,
      message: "Complaint submitted successfully.",
      complaint: {
        complaint_id: result.insertId,
        reference_number: referenceNumber,
        status: "Submitted"
      }
    });

  } catch (error) {
    next(error);
  }
});

module.exports = router;
