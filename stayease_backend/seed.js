const admin = require('firebase-admin');
const serviceAccount = require('./stayease-production-firebase-adminsdk-fbsvc-cabb48d21a.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function seed() {
    console.log("Preparing to seed 10 rooms...");
    
    // Get existing rooms to clear them out (to ensure exactly 10)
    const snapshot = await db.collection('rooms').get();
    
    let batch = db.batch();
    let count = 0;
    
    // Delete existing
    snapshot.docs.forEach(doc => {
        batch.delete(doc.ref);
        count++;
        // Batches have a limit of 500, but we assume fewer than 500 rooms exist here
    });

    if (count > 0) {
        await batch.commit();
        console.log(`Cleared ${count} old rooms.`);
    }

    // Now insert exactly 10 fresh rooms
    batch = db.batch();
    for (let i = 1; i <= 10; i++) {
        // Example Room IDs: "101", "102"
        const roomId = `10${i === 10 ? '0' : i}`; // 101 through 110. (actually 101-109, and 100)
        // Let's just do 101 to 110
        const id = (100 + i).toString();
        
        const roomRef = db.collection('rooms').doc(id);
        batch.set(roomRef, {
            status: 'Available',
            cleaningStatus: 'Ready',
            password: 'password123'
        });
    }

    await batch.commit();
    console.log("Successfully created 10 Available Rooms (101 to 110)!");
    process.exit(0);
}

seed().catch(err => {
    console.error(err);
    process.exit(1);
});
