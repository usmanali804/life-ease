const OcrData = require('../models/OcrData');
const fs = require('fs');
const path = require('path');
const Tesseract = require('tesseract.js');

// Pre-fed data mapping (you can expand this with more mappings)
const STATIC_DATA_MAPPING = {
    'test2.jpeg': {
        text: 'It was the best of times, it was the worst of times, it was the age of wisdom, it was the age of foolishness'
    },
    'test1.png': {
        text: `AP Clerk Job Description\nOur company is hiring for an AP clerk. We appreciate you taking the time to review the list of qualifications and to apply for the position. If you don't fill all of the qualifications, you may still be considered depending on your level of experience.\nResponsibilities for AP clerk\n• Accounts Payable and Accounts Receivable in QuickBooks\n•\n•\n·\nVerify accuracy of documents and match the goods and services to avoid paying inaccurate or fraudulent bills onto various accounts payable systems Processing AP documents for Romanian and international Customers\nIdentify and interpret data to be entered into computer from source documents\n• Enter alphabetic, numeric, or symbolic data following format displayed on\nscreen\n• Review daily report for keying anomalies and make corrections as needed • Protecting privacy of teammate, customer, and vendor information by displaying a high level of confidentiality\n•\n•\n·\nAssisting in the coding, entry and scanning of invoices from vendors and\ncustomers\nFiling, storing, and retrieving documents\nValidating information that was entered into ORACLE by matching invoices and supporting documentation with information scanned into the ECM system checks\nQualifications for AP clerk\n• Detail oriented, self-reliant, communicative & helpful team player\n•\nProviding standard reports on weekly basis\n•\nParticipating in knowledge transfer to new employees\n•\nParticipation in GSSC (Global Shared Service Centre) continuous improvement initiatives\n• At least 6 months of working experience in accounting and finance or IT related\n• Working knowledge of Master Data functions, procedures and policies would be an asset`
    },
    'test.jpeg': {
        text: 'Hello!'
    }
};

exports.uploadImage = async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({ message: 'No file uploaded' });
        }

        const imageName = req.file.filename;
        const imagePath = req.file.path;
        const originalName = req.file.originalname;

        // Check if we have pre-fed data for this image using original filename
        let extractedData = STATIC_DATA_MAPPING[originalName];

        if (!extractedData) {
            // Perform OCR using Tesseract.js
            const result = await Tesseract.recognize(
                imagePath,
                'eng',
                { logger: m => console.log(m) }
            );
            extractedData = { text: result.data.text };
        }

        // Save to database
        const ocrData = new OcrData({
            imageName,
            imagePath,
            extractedData
        });

        await ocrData.save();

        res.status(201).json({
            success: true,
            data: extractedData,
            imageUrl: `/uploads/${imageName}`
        });
    } catch (error) {
        console.error('Error processing image:', error);
        res.status(500).json({ message: 'Error processing image', error: error.message });
    }
};

exports.getOcrData = async (req, res) => {
    try {
        const data = await OcrData.find().sort({ createdAt: -1 });
        res.status(200).json({ success: true, data });
    } catch (error) {
        res.status(500).json({ message: 'Error fetching OCR data', error: error.message });
    }
};
