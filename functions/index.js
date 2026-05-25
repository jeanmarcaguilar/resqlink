const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.firestore();
const fcm = admin.messaging();

// Cloud Function: Send SOS notification to nearby responders
exports.sendSOSNotification = functions.firestore
  .document('emergencies/{emergencyId}')
  .onCreate(async (snap, context) => {
    const emergency = snap.data();
    const emergencyId = context.params.emergencyId;

    // Get nearby responders
    const respondersSnapshot = await db.collection('users')
      .where('role', '==', 'responder')
      .where('isOnDuty', '==', true)
      .get();

    const tokens = [];
    respondersSnapshot.forEach(doc => {
      const responder = doc.data();
      if (responder.fcmToken) {
        tokens.push(responder.fcmToken);
      }
    });

    if (tokens.length > 0) {
      const message = {
        notification: {
          title: 'New Emergency Alert',
          body: `${emergency.category} emergency at ${emergency.address}`,
        },
        data: {
          emergencyId: emergencyId,
          category: emergency.category,
          location: `${emergency.location.latitude},${emergency.location.longitude}`,
        },
        tokens: tokens,
      };

      try {
        await fcm.sendMulticast(message);
        console.log(`Notification sent to ${tokens.length} responders`);
      } catch (error) {
        console.error('Error sending notification:', error);
      }
    }

    // Notify emergency contacts
    const contactsSnapshot = await db.collection('contacts')
      .where('userId', '==', emergency.civilianId)
      .where('isEmergencyContact', '==', true)
      .get();

    contactsSnapshot.forEach(async (doc) => {
      const contact = doc.data();
      // Send SMS to emergency contact (using Twilio or similar service)
      console.log(`Sending SMS to ${contact.phoneNumber}: Emergency alert for ${emergency.civilianName}`);
    });
  });

// Cloud Function: Update emergency status
exports.updateEmergencyStatus = functions.firestore
  .document('emergencies/{emergencyId}')
  .onUpdate(async (change, context) => {
    const newData = change.after.data();
    const previousData = change.before.data();

    if (previousData.status !== newData.status) {
      // Notify civilian about status change
      const userDoc = await db.collection('users').doc(newData.civilianId).get();
      const user = userDoc.data();

      if (user && user.fcmToken) {
        const message = {
          notification: {
            title: 'Emergency Status Updated',
            body: `Status: ${newData.status}`,
          },
          data: {
            emergencyId: context.params.emergencyId,
            status: newData.status,
          },
          token: user.fcmToken,
        };

        try {
          await fcm.send(message);
        } catch (error) {
          console.error('Error sending status notification:', error);
        }
      }
    }
  });

// Cloud Function: Create disaster alert
exports.createDisasterAlert = functions.https.onCall(async (data, context) => {
  // Verify user is admin
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const userDoc = await db.collection('users').doc(context.auth.uid).get();
  const user = userDoc.data();

  if (user.role !== 'admin') {
    throw new functions.https.HttpsError('permission-denied', 'User must be admin');
  }

  const { type, severity, title, description, area, expiresAt } = data;

  const alert = {
    type,
    severity,
    title,
    description,
    area,
    issuedAt: admin.firestore.FieldValue.serverTimestamp(),
    expiresAt: new Date(expiresAt),
    isActive: true,
  };

  const alertRef = await db.collection('alerts').add(alert);

  // Send push notification to all users in affected area
  const usersSnapshot = await db.collection('users').get();
  const tokens = [];

  usersSnapshot.forEach(doc => {
    const user = doc.data();
    if (user.fcmToken) {
      tokens.push(user.fcmToken);
    }
  });

  if (tokens.length > 0) {
    const message = {
      notification: {
        title: `Disaster Alert: ${title}`,
        body: description,
      },
      data: {
        alertId: alertRef.id,
        type,
        severity,
      },
      tokens: tokens,
    };

    try {
      await fcm.sendMulticast(message);
    } catch (error) {
      console.error('Error sending disaster notification:', error);
    }
  }

  return { success: true, alertId: alertRef.id };
});

// Cloud Function: Schedule daily safety report
exports.scheduleDailySafetyReport = functions.pubsub
  .schedule('0 8 * * *')
  .timeZone('America/New_York')
  .onRun(async (context) => {
    const now = admin.firestore.FieldValue.serverTimestamp();
    
    // Get yesterday's emergencies
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    
    const emergenciesSnapshot = await db.collection('emergencies')
      .where('createdAt', '>=', yesterday)
      .get();

    const report = {
      date: yesterday,
      totalEmergencies: emergenciesSnapshot.size,
      categories: {},
      resolved: 0,
      active: 0,
      createdAt: now,
    };

    emergenciesSnapshot.forEach(doc => {
      const emergency = doc.data();
      report.categories[emergency.category] = (report.categories[emergency.category] || 0) + 1;
      
      if (emergency.status === 'resolved') {
        report.resolved++;
      } else {
        report.active++;
      }
    });

    await db.collection('dailyReports').add(report);
    
    console.log('Daily safety report generated');
  });

// Cloud Function: Cleanup old alerts
exports.cleanupOldAlerts = functions.pubsub
  .schedule('0 0 * * *')
  .timeZone('UTC')
  .onRun(async (context) => {
    const now = new Date();
    
    const alertsSnapshot = await db.collection('alerts')
      .where('expiresAt', '<', now)
      .get();

    const batch = db.batch();
    alertsSnapshot.forEach(doc => {
      batch.update(doc.ref, { isActive: false });
    });

    await batch.commit();
    console.log(`Deactivated ${alertsSnapshot.size} expired alerts`);
  });

// Cloud Function: Update user last active
exports.updateUserLastActive = functions.firestore
  .document('users/{userId}')
  .onUpdate(async (change, context) => {
    await change.after.ref.update({
      lastActiveAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });
