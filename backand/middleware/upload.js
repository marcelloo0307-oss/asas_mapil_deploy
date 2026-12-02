const multer = require('multer');
const path = require('path');
const fs = require('fs');
const os = require('os');

// Di Vercel Serverless, direktori proyek bersifat read-only; gunakan /tmp agar tidak crash
const uploadDir = process.env.VERCEL
  ? path.join(os.tmpdir(), 'uploads', 'products')
  : path.join(__dirname, '..', 'uploads', 'products');

try {
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }
} catch (err) {
  console.warn('⚠️ Tidak dapat membuat folder upload:', err.message);
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `bakpao-${uniqueSuffix}${ext}`);
  },
});

const fileFilter = (req, file, cb) => {
  const allowedTypes = /jpeg|jpg|png|webp/;
  const extname = allowedTypes.test(path.extname(file.originalname).toLowerCase());
  const mimetype = allowedTypes.test(file.mimetype);

  if (extname && mimetype) {
    return cb(null, true);
  }
  cb(new Error('Hanya format file gambar (JPEG, JPG, PNG, WEBP) yang diperbolehkan!'));
};

const upload = multer({
  storage: storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5 MB
  fileFilter: fileFilter,
});

module.exports = upload;

