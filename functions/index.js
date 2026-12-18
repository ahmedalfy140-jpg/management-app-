
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

initializeApp();

const db = getFirestore();

exports.addWorkspaceMember = onCall(async (request) => {
  // 1. Check authentication
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "You must be logged in."
    );
  }

  const currentUserId = request.auth.uid;
  const workspaceId = request.data.workspaceId;
  const email = request.data.email;

  // 2. Validate input
  if (
    typeof workspaceId !== "string" ||
   workspaceId.trim().length === 0 ||
    typeof email !== "string" ||
    email.trim().length === 0
  ) {
    throw new HttpsError(
      "invalid-argument",
      "Workspace ID and email are required."
    );
  }

  try {
    // 3. Check workspace owner
    const workspaceRef = db.collection("workspaces").doc(workspaceId);
    const workspaceSnapshot = await workspaceRef.get();

    if (!workspaceSnapshot.exists) {
      throw new HttpsError("not-found", "Workspace not found.");
    }

    const workspaceData = workspaceSnapshot.data();

    if (workspaceData.ownerId !== currentUserId) {
      throw new HttpsError(
        "permission-denied",
        "Only the workspace owner can add members."
      );
    }

    // 4. Find user by email
    let invitedUser;

    try {
      invitedUser = await getAuth().getUserByEmail(
        email.trim().toLowerCase()
      );
    } catch (error) {
      if (error.code === "auth/user-not-found") {
        throw new HttpsError(
          "not-found",
          "No account found with this email."
        );
      }
      throw error;
    }

    // 5. Get user profile
    const userRef = db.collection("users").doc(invitedUser.uid);
    const userSnapshot = await userRef.get();

    if (!userSnapshot.exists) {
      throw new HttpsError(
        "failed-precondition",
        "User profile not found."
      );
    }

    const userData = userSnapshot.data();

    // 6. Add member atomically
    const memberRef = workspaceRef
      .collection("members")
      .doc(invitedUser.uid);

    await db.runTransaction(async (transaction) => {
      const memberSnapshot = await transaction.get(memberRef);

      if (memberSnapshot.exists) {
        throw new HttpsError(
          "already-exists",
          "This user is already a workspace member."
        );
      }

      transaction.set(memberRef, {
        name: userData.name || "",
        email: userData.email || invitedUser.email || "",
        photoUrl: userData.photoUrl || null,
        role: "member",
        joinedAt: FieldValue.serverTimestamp(),
      });

      transaction.update(workspaceRef, {
        memberIds: FieldValue.arrayUnion(invitedUser.uid),
      });
    });

    return {
      success: true,
      message: "Member added successfully.",
    };
  } catch (error) {
    if (error instanceof HttpsError) {
      throw error;
    }

    console.error("Add workspace member error:", error);

    throw new HttpsError(
      "internal",
      "Could not add workspace member."
    );
  }
});
