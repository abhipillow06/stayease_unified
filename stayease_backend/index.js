const express = require('express');
const cors = require('cors');
const admin = require('firebase-admin');

// Initialize Express App
const app = express();
app.use(cors());
app.use(express.json());

// Initialize Firebase Admin with the downloaded Service Account Key
try {
    const serviceAccount = require('./stayease-production-firebase-adminsdk-fbsvc-cabb48d21a.json');
    admin.initializeApp({
        credential: admin.credential.cert(serviceAccount)
    });
    console.log('Firebase Admin Initialized securely with Service Account key.');
} catch (error) {
    console.log('Firebase Admin could not initialize correctly: ', error.message);
}

app.post('/api/food/order', async (req, res) => {
    const { items, total, userId, roomNumber } = req.body;

    // Simulate sending to restaurant POS
    console.log(`\n--- NEW FOOD ORDER ---`);
    console.log(`Room: ${roomNumber || 'Unknown'}`);
    console.log(`User: ${userId || 'Unknown'}`);
    console.log(`Items: ${JSON.stringify(items)}`);
    console.log(`Total: ₹${total}`);
    console.log(`Status: Transmitted to restaurant dashboard`);
    console.log(`-----------------------\n`);

    try {
        if (admin.apps.length > 0) {
            await admin.firestore().collection('staff_notifications').add({
                type: 'food',
                userId: userId || 'Unknown',
                roomNumber: roomNumber || 'Unknown',
                items: items || [],
                total: total || 0,
                timestamp: admin.firestore.FieldValue.serverTimestamp(),
                status: 'pending'
            });
            console.log('Saved food order to staff_notifications');
        }
    } catch (dbError) {
        console.error('Error saving to Firestore:', dbError);
    }

    res.status(200).json({ success: true, message: 'Order sent to restaurant' });
});

app.post('/api/service/request', async (req, res) => {
    const { items, customRequest, userId, roomNumber } = req.body;

    console.log(`\n--- NEW ROOM SERVICE REQUEST ---`);
    console.log(`Room: ${roomNumber || 'Unknown'}`);
    console.log(`User: ${userId || 'Unknown'}`);
    if (items && items.length > 0) {
        console.log(`Requested Items: ${items.join(', ')}`);
    }
    if (customRequest) {
        console.log(`Custom Note: ${customRequest}`);
    }
    console.log(`Status: Transmitted to housekeeping dashboard`);
    console.log(`--------------------------------\n`);

    try {
        if (admin.apps.length > 0) {
            await admin.firestore().collection('staff_notifications').add({
                type: 'service',
                userId: userId || 'Unknown',
                roomNumber: roomNumber || 'Unknown',
                items: items || [],
                customRequest: customRequest || '',
                timestamp: admin.firestore.FieldValue.serverTimestamp(),
                status: 'pending'
            });
            console.log('Saved service request to staff_notifications');
        }
    } catch (dbError) {
        console.error('Error saving to Firestore:', dbError);
    }

    res.status(200).json({ success: true, message: 'Room service request received' });
});

app.post('/api/incident/report', async (req, res) => {
    const { disasterType, severity, location, textReport, hasMedia, hasVoice } = req.body;

    // Simulate sending to hotel management
    console.log(`\n=== EMERGENCY ALERT RECEIVED ===`);
    console.log(`Type: ${disasterType}`);
    console.log(`Severity: ${severity}`);
    console.log(`Location: ${location}`);
    console.log(`Description: ${textReport}`);
    console.log(`Attachments: Media(${hasMedia}) Voice(${hasVoice})`);

    // Route to proper management
    if (disasterType === 'Fire') {
        console.log(`=> Routing alert to Fire Management System`);
    } else if (disasterType === 'Medical Emergency' || disasterType === 'Accident') {
        console.log(`=> Routing alert to Health/Medical Department`);
    } else {
        console.log(`=> Routing alert to General Hotel Security`);
    }
    console.log(`================================\n`);

    // Broadcast FCM Notification
    const payload = {
        notification: {
            title: `EMERGENCY ALERT: ${disasterType}`,
            body: `An emergency has been reported. Severity: ${severity}. Please stay safe and follow instructions.`,
        },
        topic: 'emergencies'
    };

    try {
        if (admin.apps.length > 0) {
            await admin.messaging().send(payload);
            console.log('Successfully sent FCM message');
        } else {
            console.log('Skipping FCM send: Admin SDK not configured correctly.');
        }
    } catch (error) {
        console.log('Error sending FCM message (ignoring due to dev environment):', error.message);
    }

    res.status(200).json({ success: true, message: 'Incident reported to management and notifications dispatch initiated.' });
});

const PORT = 3000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server running on http://0.0.0.0:${PORT}`);
});
