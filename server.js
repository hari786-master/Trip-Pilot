import express from "express";
import cors from "cors";
import axios from "axios"
import jwt from "jsonwebtoken";
import cookieParser from "cookie-parser";
import pool from "./db.js";
import dotenv from 'dotenv';
import cloudinary from "cloudinary";




dotenv.config();

const PORT = process.env.PORT || 3000;
const app = express();

app.use(cors({
    origin: "*",
    credentials: true
}));

cloudinary.config({
    cloud_name: process.env.CLOUD_NAME,
    api_key: process.env.CLOUD_API_KEY,
    api_secret: process.env.CLOUD_API_SECRET,
});

app.use(express.json());
app.use(express.static("public"));
app.use(cookieParser());


const ZOHO_AUTH_URL = "https://accounts.zoho.in/oauth/v2/auth";
const ZOHO_TOKEN_URL = "https://accounts.zoho.in/oauth/v2/token";

//It will uplode the image url to the remote cloud storage and return the upload result

app.post("/upload_from_url", async (req, res) => {
    try {
        const { imageUrl } = req.body;
        console.log("Uploading image from URL:", imageUrl)
        if (!imageUrl) {
            return res.status(400).json({ error: "Image URL required" });
        }

        const result = await cloudinary.uploader.upload(imageUrl, {
            folder: "my_app_images",
        });

        return res.json({
            message: "Uploaded successfully",
            imageUrl: result.secure_url,
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({ error: "Upload failed" });
    }
});


async function upload_image_url(image_url) {
    try {
        if (!image_url)
            return "";
        const result = await cloudinary.uploader.upload(image_url, {
            folder: "my_app_images",
        });
        return result.secure_url;
    } catch (error) {
        return "https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg"
    }

}


app.get("/auth/zoho", (req, res) => {
    // return res.redirect(`https://trip-pilot-8080.zcodecorp.in/?access_token=${"11"}&name=${"Hari"}&email=${"hari@zohocorp.com"}&profile=${"https://res.cloudinary.com/durykcmfs/image/upload/v1772347090/zdzjg90rqjo3iznlelvy.jpg"}`);
    // return res.redirect(`https://pali-client.csez.zohocorpin.com:8000/?access_token=${"10"}&name=${"Menaka"}&email=${"email"}&profile=${"https://res.cloudinary.com/durykcmfs/image/upload/v1772346550/l2wfjmepgdu6fnvoty74.jpg"}`);

    const clientId = process.env.ZOHO_CLIENT_ID;
    const redirectUri = process.env.ZOHO_REDIRECT_URI;
    const type = req.query.state;
    console.log("state: ", type);
    const scope = "AaaServer.profile.Read,openid,email,profile";

    const authUrl =
        `${ZOHO_AUTH_URL}?scope=${scope}` +
        `&client_id=${clientId}` +
        `&response_type=code` +
        `&access_type=offline` +
        `&redirect_uri=${redirectUri}` +
        `&state=${type}`;

    res.redirect(authUrl);
});



app.get("/auth/zoho/callback", async (req, res) => {
    const code = req.query.code;
    const state = req.query.state;
    if (!code) {
        return res.send("Authorization code missing");
    }

    try {
        const tokenResponse = await axios.post(
            ZOHO_TOKEN_URL,
            null, {
            params: {
                grant_type: "authorization_code",
                client_id: process.env.ZOHO_CLIENT_ID,
                client_secret: process.env.ZOHO_CLIENT_SECRET,
                redirect_uri: process.env.ZOHO_REDIRECT_URI,
                code: code,
            },
        }
        );

        console.log("Zoho Token Response:", tokenResponse.data);

        const accessToken = tokenResponse.data.access_token;

        if (!accessToken) {
            return res.send("Access token missing from Zoho");
        }

        const userResponse = await axios.get(
            "https://accounts.zoho.in/oauth/user/info", {
            headers: {
                Authorization: `Zoho-oauthtoken ${accessToken}`,
            },
        }
        );

        const email = userResponse.data.Email;
        const name = userResponse.data.Display_Name;
        const jwt_token = tokenResponse.data.id_token;
        const decoded = jwt.decode(jwt_token);




        console.log("Logged in user email:", email);

        if (!email) {
            return res.send("Zoho login failed: email not found");
        }
        const [existingUser] = await pool.execute(
            "SELECT * FROM users WHERE email = ?", [email]
        );


        if (existingUser.length > 0 && state === "web") {
            const userId = existingUser[0].user_id;
            const profile_img = existingUser[0].profile_img;


            console.log(userId)
            return res.redirect(`https://trip-pilot-8080.zcodecorp.in/?access_token=${userId}&name=${name}&email=${email}&profile=${profile_img}`);
            // return res.redirect(`https://pali-client.csez.zohocorpin.com:8000/?access_token=${userId}&name=${name}&email=${email}&profile=${profile_img}`);
        }

        if (existingUser.length > 0 && state == "desktop") {
            const userId = existingUser[0].user_id;
            const profile_img = existingUser[0].profile_img;
            return res.redirect(
                `trip-management://main?#access_token=${userId}&email=${email}&profile=${profile_img}`
            );
        }


        // const cloud_img_url = await axios.post("https://trip-pilot-3000.zcodecorp.in/upload_from_url", {
        //     imageUrl: decoded.picture
        // }); // it will upload the image to the cloud and return the uploaded image URL

        const update_img_url = await upload_image_url(decoded.picture);

        const userId = await addUser(name, email, update_img_url);


        if (state == "desktop") {
            return res.redirect(
                `trip-management://main?#access_token=${userId}&name=${name}&email=${email}&profile=${update_img_url}`
            );
        } else if (state == "web") {
            // return res.redirect(`https://pali-client.csez.zohocorpin.com:8000/?access_token=${userId}&name=${name}&email=${email}&profile=${cloud_img_url.data.imageUrl}`);
            return res.redirect(`https://trip-pilot-8080.zcodecorp.in/?access_token=${userId}&name=${name}&email=${email}&profile=${update_img_url}`);
        }

    } catch (error) {
        console.error(error.response || error.message);
        res.send("Error getting access token");
    }
});


//@ This is for logout API
app.get("/logout", async (req, res) => {
    const state = req.query.state;
    if (state == "desktop") {
        return res.redirect(
            `https://accounts.zoho.in/logout?servicename=ZohoChat&serviceurl=trip-management://main`
        );
    } else if (state == "web") {
        return res.redirect(`https://accounts.zoho.in/logout?servicename=ZohoChat&serviceurl=https://trip-pilot-8080.zcodecorp.in`)
    }
})



//@ This is used to insert the new user details
const addUser = async (name, email, profile) => {
    const query = `
      INSERT INTO users (name, email, profile_img)
      VALUES (?, ?, ?)
    `;
    const [result] = await pool.execute(query, [name, email, profile]);
    return result.insertId;
};


//@ This is return the all trips for the current login user
app.get("/all_trips", async (req, res) => {
    try {
        const { id } = req.query;

        if (!id) {
            return res.status(400).json({
                status: "error",
                message: "User id is required"
            });
        }

        const [rows] = await pool.execute(
            `SELECT 
                t.trip_id,
                t.trip_name,
                t.city_name,
                t.start_date,
                t.end_date,
                t.image_src,
                t.created_by,
                r.role_name,
                u.name AS creator_name,
                u.profile_img AS creator_profile,

                (SELECT COUNT(*) 
                FROM trip_members 
                WHERE trip_id = t.trip_id) AS total_members

            FROM trips t

            LEFT JOIN users u 
                ON t.created_by = u.user_id

            LEFT JOIN trip_members tm 
                ON t.trip_id = tm.trip_id

            LEFT JOIN user_roles ur 
                ON t.trip_id = ur.trip_id AND ur.user_id = ?

            LEFT JOIN roles r 
                ON ur.role_id = r.role_id

            WHERE t.created_by = ? OR tm.user_id = ?

            GROUP BY t.trip_id

            ORDER BY t.created_at DESC`,
            [id, id, id]
        );

        // const [rows] = await pool.execute(
        //     `SELECT DISTINCT 
        //         t.trip_id,
        //         t.trip_name,
        //         t.city_name,
        //         t.start_date,
        //         t.end_date,
        //         t.image_src,
        //         t.created_by,
        //         r.role_name,
        //         u.name AS creator_name,
        //         u.profile_img AS creator_profile
        //     FROM trips t
        //     LEFT JOIN users u 
        //             ON t.created_by = u.user_id
        //     LEFT JOIN trip_members tm 
        //             ON t.trip_id = tm.trip_id
        //     LEFT JOIN user_roles ur 
        //             ON t.trip_id = ur.trip_id AND ur.user_id = ?
        //     LEFT JOIN roles r 
        //             ON ur.role_id = r.role_id
        //     WHERE t.created_by = ? OR tm.user_id = ?
        //     ORDER BY t.created_at DESC`,
        //     [id, id, id]
        // );




        const today = new Date();
        today.setHours(0, 0, 0, 0);

        const trip_data = rows.map(row => {

            const startDate = new Date(row.start_date);
            const endDate = new Date(row.end_date);

            startDate.setHours(0, 0, 0, 0);
            endDate.setHours(0, 0, 0, 0);

            let tripStatus = "";

            if (today < startDate)
                tripStatus = "UPCOMING";
            else if (today > endDate)
                tripStatus = "COMPLETED";
            else
                tripStatus = "ACTIVE";

            return {
                trip_id: String(row.trip_id),
                name: row.trip_name,
                location: row.city_name,

                start_date: new Date(startDate).toLocaleString("en-IN", {
                    day: "2-digit",
                    month: "short",
                    year: "2-digit",
                }),

                end_date: new Date(endDate).toLocaleString("en-IN", {
                    day: "2-digit",
                    month: "short",
                    year: "2-digit",
                }),

                status: tripStatus,
                image: row.image_src,
                trip_role: row.role_name || "",
                created_by_name: row.creator_name,
                created_by_profile: row.creator_profile,
                created_by_id: String(row.created_by),
                total_members: row.total_members

            };
        });

        const active_trip = trip_data.find(trip => trip.status === "ACTIVE");
        const not_active_trip = trip_data.filter(trip => trip.status !== "ACTIVE");

        const response = active_trip
            ? [active_trip, ...not_active_trip]
            : not_active_trip;

        res.status(200).json({
            status: "success",
            code: 200,
            data: response
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({
            status: "error",
            message: "Server error"
        });
    }
});


app.get("/get_trip_overview", async (req, res) => {
    console.log("Get trip overview")
    const { trip_id } = req.query;
    try {
        if (!trip_id)
            return res.status(400).json({ message: "trip id required" });

        const [expense_data] = await pool.execute(
            `SELECT  
                SUM(CASE WHEN category_id = 1 THEN amount ELSE 0 END) AS food,
                SUM(CASE WHEN category_id = 2 THEN amount ELSE 0 END) AS accommodation,
                SUM(CASE WHEN category_id = 3 THEN amount ELSE 0 END) AS travel,
                SUM(CASE WHEN category_id = 4 THEN amount ELSE 0 END) AS others FROM expenses 
                WHERE trip_id = ?`, [trip_id]
        );
        const [member_count] = await pool.execute(`SELECT COUNT(*) AS count FROM trip_members WHERE trip_id = ?`, [trip_id])
        return res.status(200).json(
            {
                data: [
                    {
                        food_expenses: parseFloat(expense_data[0].food) || 0,
                        accommodation_expenses: parseFloat(expense_data[0].accommodation) || 0,
                        travel_expenses: parseFloat(expense_data[0].travel) || 0,
                        other_expenses: parseFloat(expense_data[0].others) || 0,
                        per_person_amount: Math.floor((
                            (parseFloat(expense_data[0].food) || 0) +
                            (parseFloat(expense_data[0].accommodation) || 0) +
                            (parseFloat(expense_data[0].travel) || 0) +
                            (parseFloat(expense_data[0].others) || 0)
                        ) / (member_count[0].count || 0)) || 0
                    }],
                status: "success",
                code: 200
            })
        // return res.status(200).json({
        //     data: [
        //         {
        //             food_expenses: parseFloat(expense_data[0].food) || 0,
        //             accommodation_expenses: parseFloat(expense_data[0].accommodation) || 0,
        //             travel_expenses: parseFloat(expense_data[0].travel) || 0,
        //             other_expenses: parseFloat(expense_data[0].others) || 0,
        //             per_person_amount: (
        //                 (
        //                     (parseFloat(expense_data[0].food) || 0) +
        //                     (parseFloat(expense_data[0].accommodation) || 0) +
        //                     (parseFloat(expense_data[0].travel) || 0) +
        //                     (parseFloat(expense_data[0].others) || 0)
        //                 ) / (member_count[0].count || 1)
        //             ).toFixed(2)
        //         }
        //     ],
        //     status: "success",
        //     code: 200
        // });


    } catch (error) {
        res.status(500).json({
            status: "error",
            message: "Server error"
        });
    }
})


app.get("/all_users", async (req, res) => {

    try {
        const { trip_id } = req.query;

        let [rows] = await pool.execute(
            `SELECT 
            u.user_id,
            u.profile_img,
            u.name,
            u.email,
            r.role_name
        FROM trip_members tm
        JOIN users u 
            ON tm.user_id = u.user_id
        LEFT JOIN user_roles ur 
            ON ur.user_id = tm.user_id 
            AND ur.trip_id = tm.trip_id
        LEFT JOIN roles r 
            ON ur.role_id = r.role_id
        WHERE tm.trip_id = ?;`, [trip_id]
        );

        rows = rows.reverse();

        if (rows.length === 0) {
            return res.status(200).json({
                status: "success",
                code: 200,
                data: []
            });
        }
        res.status(200).json({
            status: "success",
            code: 200,
            data: rows.map(row => ({
                user_id: row.user_id + "",
                name: row.name,
                email: row.email,
                role: row.role_name,
                user_profile: row.profile_img
            }))
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({
            status: "error",
            message: "Server error"
        });
    }
});




// @ Get all invited members for a particular trip
app.get("/get_trip_members", async (req, res) => {
    console.log("Get invited member called");

    const { trip_id } = req.query;

    if (!trip_id) {
        return res.status(400).json({
            status: "error",
            code: 400,
            message: "trip_id is required"
        });
    }

    try {
        const [members] = await pool.execute(
            `SELECT 
                ti.invitation_id,
                u.user_id,
                u.name,
                u.email,
                u.profile_img,
                r.role_name,        
                ti.status,
                ti.created_at
            FROM trip_invitations ti
            JOIN users u 
                ON ti.user_id = u.user_id
            JOIN roles r 
                ON ti.role_id = r.role_id 
            WHERE ti.trip_id = ?
            ORDER BY ti.created_at DESC`, [trip_id]
        );

        // console.log("Members data")
        // console.log(members)

        res.status(200).json({
            status: "success",
            code: 200,
            data: members.map(member => ({
                invitation_id: String(member.invitation_id),
                user_id: String(member.user_id),
                user_name: member.name,
                email: member.email,
                role: member.role_name,
                status: member.status,
                invited_at: member.created_at,
                user_profile: member.profile_img
            }))
        });

    } catch (error) {
        console.error("Error fetching invited members:", error);

        res.status(500).json({
            status: "error",
            code: 500,
            message: "Server error"
        });
    }
});


app.get("/get_trip_emergency_contacts", async (req, res) => {

    try {
        const { trip_id } = req.query;

        if (!trip_id)
            return res.status(400).json({ message: "trip id required" })

        const [emergency_contacts] = await pool.execute("SELECT * FROM safety WHERE trip_id = ?", [trip_id]);

        res.status(200).json({
            status: "success",
            code: 200,
            data: emergency_contacts.map(contact => ({
                contact_name: contact.contact_name,
                emergency_mobile_num: contact.emergency_mobile_num
            }))
        });
    } catch (error) {
        console.log(error);
    }
})



//@ This is used to add the new trip
app.post("/add_trip", async (req, res) => {

    //@ Create separate connection for transaction
    const connection = await pool.getConnection();

    try {
        const { trip_name, city_name, start_date, end_date, created_by, image_url } = req.body;


        console.log("Add trip called");
        console.log("Parameters:", trip_name, city_name, start_date, end_date, created_by);

        //@ Validate required fields
        if (!trip_name || !city_name || !start_date || !end_date || !created_by) {
            return res.status(400).json({
                status: "error",
                message: "All fields are required"
            });
        }

        //@ Convert DD-MM-YYYY to Date object safely
        const convertDDMMYYYY = (dateStr) => {
            const [day, month, year] = dateStr.split("-");
            return new Date(year, month - 1, day);
        };

        //@ Format date as YYYY-MM-DD (MySQL format)
        const formatDate = (dateObj) => {
            return (
                dateObj.getFullYear() + "-" +
                String(dateObj.getMonth() + 1).padStart(2, "0") + "-" +
                String(dateObj.getDate()).padStart(2, "0")
            );
        };

        const startDateObj = convertDDMMYYYY(start_date);
        const endDateObj = convertDDMMYYYY(end_date);

        //@ Validate date logic
        if (startDateObj > endDateObj) {
            return res.status(400).json({
                status: "error",
                message: "End date must be after start date"
            });
        }

        let update_img_url = await upload_image_url(image_url);
        update_img_url = update_img_url || "https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg";

        //@ Begin transaction
        await connection.beginTransaction();

        //@ Insert trip
        const [tripResult] = await connection.execute(
            `INSERT INTO trips 
            (trip_name, city_name, start_date, end_date, created_by, image_src)
             VALUES (?, ?, ?, ?, ?, ?)`,
            [
                trip_name,
                city_name,
                formatDate(startDateObj),
                formatDate(endDateObj),
                created_by,
                update_img_url
            ]
        );




        const tripId = tripResult.insertId;

        //@ Insert trip member
        await connection.execute(
            `INSERT INTO trip_members (trip_id, user_id)
             VALUES (?, ?)`,
            [tripId, created_by]
        );

        // @ Get SUPER_ORGANIZER role id
        const [roleRows] = await connection.execute(
            `SELECT role_id FROM roles WHERE role_name = 'SUPER_ORGANIZER'`
        );

        const adminRoleId = roleRows[0].role_id;


        //@ Assign user role
        await connection.execute(
            `INSERT INTO user_roles (user_id, role_id, trip_id)
             VALUES (?, ?, ?)`,
            [created_by, adminRoleId, tripId]
        );

        await connection.execute(
            `INSERT INTO trip_invitations(user_id, role_id, trip_id,status)
             VALUES (?, ?, ?,?)`,
            [created_by, adminRoleId, tripId, "CREATOR"]
        );






        //@ Calculate total days
        const totalDays =
            Math.floor((endDateObj - startDateObj) / (1000 * 60 * 60 * 24)) + 1;

        //@ Insert itinerary days automatically
        for (let i = 0; i < totalDays; i++) {

            const currentDate = new Date(startDateObj);
            currentDate.setDate(startDateObj.getDate() + i);

            await connection.execute(
                `INSERT INTO itinerary (trip_id, itinerary_date, day_number)
                 VALUES (?, ?, ?)`,
                [tripId, formatDate(currentDate), i + 1]
            );
        }

        //@ Commit transaction
        await connection.commit();

        res.status(201).json({
            status: "success",
            message: "Trip created successfully",
            tripId: tripId
        });

    } catch (error) {

        //@ Rollback if any error
        await connection.rollback();
        console.error("Error creating trip:", error);

        res.status(500).json({
            status: "error",
            message: "Server error"
        });

    } finally {

        //@ Release connection
        connection.release();
    }
});


//@ Dummy api
app.get("/request", async (req, res) => {
    return res.status(200).json({
        status: "success",
        code: 200
    })
})

app.get("/get_trip_days", async (req, res) => {
    const { trip_id } = req.query;

    const [rows] = await pool.execute(
        `SELECT day_number
         FROM itinerary
         WHERE trip_id = ?
         ORDER BY itinerary_date ASC`,
        [trip_id]
    );
    res.status(200).json(
        {
            status: "success",
            code: 200,
            "data": rows.map(a => ({
                "day_number": ("DAY " + a.day_number)
            }))
        });
});



//@ This is used to invite the member
app.post("/invite_member", async (req, res) => {
    console.log("inside the invite member")
    const connection = await pool.getConnection();

    try {
        const { trip_id, email, role_id, sender_id } = req.body;

        console.log(trip_id, email, role_id)

        if (!trip_id || !email || !role_id) {
            return res.status(400).json({
                message: "trip_id, email, role_name are required"
            });
        }

        //@ Get user_id using email
        const [users] = await connection.execute(
            "SELECT user_id FROM users WHERE email = ?", [email]
        );

        if (users.length === 0) {
            return res.status(404).json({
                message: "User not found"
            });
        }

        const user_id = users[0].user_id;

        //@ Get role_id using role_name
        const [roles] = await connection.execute(
            "SELECT role_name FROM roles WHERE role_id = ?", [Number(role_id)]
        );



        if (roles.length === 0) {
            return res.status(400).json({
                message: "Invalid role_name"
            });
        }

        const role_name = roles[0].role_name;

        //@ Check the member already a member
        const [existingMember] = await connection.execute(
            "SELECT 1 FROM trip_members WHERE trip_id = ? AND user_id = ?", [trip_id, user_id]
        );

        if (existingMember.length > 0) {
            return res.status(400).json({
                message: "User is already a member of this trip"
            });
        }

        //@ Check already invited
        const [existingInvite] = await connection.execute(
            "SELECT 1 FROM trip_invitations WHERE trip_id = ? AND user_id = ?", [trip_id, user_id]
        );

        if (existingInvite.length > 0) {
            return res.status(400).json({
                message: "User already invited"
            });
        }

        //@ Insert invitation using role_id
        await connection.execute(
            `INSERT INTO trip_invitations (trip_id, user_id, role_id, status)
             VALUES (?, ?, ?, 'PENDING')`, [trip_id, user_id, Number(role_id)]
        );

        const tripName = await getTripNameById(connection, trip_id);
        const formattedRoleName = role_name.charAt(0).toUpperCase() + role_name.slice(1).toLowerCase();

        //@ Create notification
        await create_notification(connection, {
            trip_id,
            type_code: "INVITATION",
            message: `You have been invited to join the trip "${tripName} as a "${formattedRoleName}".`,
            receiver_ids: [user_id],
            sender_id
        });



        res.status(201).json({
            message: "Invitation sent successfully"
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: "Server error"
        });
    } finally {
        connection.release();
    }
});


//@ This is for delete the member
app.post("/delete_member", async (req, res) => {
    const connection = await pool.getConnection();
    console.log("inside the delete member");
    try {
        const { trip_id, user_id, sender_id } = req.body;
        console.log("Delete member para meter : " + trip_id, user_id, sender_id);
        if (!trip_id || !user_id) {
            return res.status(400).json({
                message: "trip_id and user_id are required"
            });
        }

        await connection.beginTransaction();

        //@  Check if member exists in trip_members
        const [member] = await connection.execute(
            `SELECT 1 FROM trip_members WHERE trip_id = ? AND user_id = ?`, [trip_id, user_id]
        );


        if (member.length > 0) {

            //@ Delete from trip_members
            await connection.execute(`DELETE FROM trip_members WHERE trip_id = ? AND user_id = ?`, [trip_id, user_id]);

            //@ Delete from user_roles
            await connection.execute(`DELETE FROM user_roles WHERE trip_id = ? AND user_id = ?`, [trip_id, user_id]);

        }

        //@ Delete from trip_invitations
        await connection.execute(`DELETE FROM trip_invitations WHERE trip_id=? AND user_id =?`, [trip_id, user_id]);

        //@ Send the notification
        const tripName = await getTripNameById(connection, trip_id);

        await create_notification(connection, {
            trip_id,
            type_code: "MEMBER REMOVED",
            message: `You have been removed from the trip "${tripName}" by the organizer.`,
            receiver_ids: [user_id],
            sender_id

        });

        await connection.commit();


        res.status(200).json({
            message: "Member removed successfully"
        });

    } catch (error) {
        await connection.rollback();
        console.error(error);
        res.status(500).json({
            message: "Server error"
        });

    } finally {
        connection.release();
    }
});




//@ Update member 
app.post("/update_member", async (req, res) => {
    const connection = await pool.getConnection();
    console.log("==========================......Update member called")
    try {
        const { trip_id, user_id, role_id, sender_id } = req.body;
        console.log(trip_id, user_id, role_id, sender_id)

        if (!trip_id || !user_id || !role_id || !sender_id) {
            return res.status(400).json({
                message: "trip_id, user_id and role_id required!"
            });
        }

        await connection.beginTransaction();

        // Check invitation status
        const [invite] = await connection.execute(
            `SELECT status 
             FROM trip_invitations 
             WHERE trip_id = ? AND user_id = ?`,
            [trip_id, user_id]
        );

        if (invite.length === 0) {
            await connection.rollback();
            return res.status(404).json({
                message: "Invitation not found"
            });
        }

        if (invite[0].status === "ACCEPTED") {
            // Update role for accepted member
            await connection.execute(
                `UPDATE user_roles 
                 SET role_id = ? 
                 WHERE trip_id = ? AND user_id = ?`,
                [role_id, trip_id, user_id]
            );
        }

        const [role_data] = await connection.execute(
            `SELECT * FROM roles WHERE role_id = ?`,
            [role_id]
        )

        // Update role for pending member
        await connection.execute(
            `UPDATE trip_invitations 
                 SET role_id = ? 
                 WHERE trip_id = ? AND user_id = ?`,
            [role_id, trip_id, user_id]
        );

        const [trip_data] = await connection.execute("SELECT * FROM trips WHERE trip_id = ?", [trip_id])


        console.log("before notified for user")
        // Create notification
        await create_notification(connection, {
            trip_id,
            type_code: "ROLE UPDATE",
            message: `Your role has been updated ${role_data[0].role_name} in the trip "${trip_data[0].trip_name}" by the organizer.`,
            receiver_ids: [user_id],
            sender_id
        });
        console.log("after notified for user")


        await connection.commit();

        res.status(200).json({
            message: "Member Updated successfully"
        });

    } catch (error) {
        await connection.rollback();
        res.status(500).json({
            message: "Server error"
        });
    } finally {
        connection.release();
    }
});



app.post("/accept_invitation", async (req, res) => {
    const connection = await pool.getConnection();

    try {
        const { notification_id, trip_id, user_id } = req.body;

        await connection.beginTransaction();

        //@ Get pending invitation
        const [invitation_data] = await connection.execute(`
            SELECT invitation_id, role_id 
            FROM trip_invitations 
            WHERE trip_id = ? AND user_id = ? AND status = 'PENDING'
        `, [trip_id, user_id]);

        if (invitation_data.length === 0) {
            await connection.rollback();
            return res.status(400).json({
                message: "Invalid or already accepted invitation"
            });
        }

        const { invitation_id, role_id } = invitation_data[0];

        //@ Update invitation status
        await connection.execute(
            `UPDATE trip_invitations 
             SET status = 'ACCEPTED' 
             WHERE invitation_id = ?`,
            [invitation_id]
        );

        //@ Add to trip_members
        await connection.execute(
            `INSERT INTO trip_members (trip_id, user_id) 
             VALUES (?, ?)`,
            [trip_id, user_id]
        );

        //@ Delete notification
        await connection.execute(
            `DELETE FROM notification_users 
             WHERE notification_id = ? AND user_id = ?`,
            [notification_id, user_id]
        );

        //@ Assign role
        await connection.execute(
            `INSERT INTO user_roles (user_id, role_id, trip_id) 
             VALUES (?, ?, ?)`,
            [user_id, role_id, trip_id]
        );

        await connection.commit();

        res.status(201).json({
            message: "Invitation accepted, member added to trip"
        });

    } catch (error) {
        await connection.rollback();
        console.error(error);
        res.status(500).json({ message: "Server error" });
    } finally {
        connection.release();
    }
});


app.post("/deny_invitation", async (req, res) => {
    const connection = await pool.getConnection();

    try {
        const { notification_id, trip_id, user_id } = req.body;

        //@ Get pending invitation
        const [invitation_data] = await connection.execute(`
            SELECT invitation_id, role_id 
            FROM trip_invitations 
            WHERE trip_id = ? AND user_id = ? AND status = 'PENDING'
        `, [trip_id, user_id]);

        if (invitation_data.length === 0) {
            await connection.rollback();
            return res.status(400).json({
                message: "Invalid or already deny invitation"
            });
        }

        const invitation_id = invitation_data[0].invitation_id;

        //@ Update invitation status
        await connection.execute(
            `UPDATE trip_invitations 
             SET status = 'DECLINED' 
             WHERE invitation_id = ?`,
            [invitation_id]
        );


        //@ Delete notification
        await connection.execute(
            `DELETE FROM notification_users 
             WHERE notification_id = ? AND user_id = ?`,
            [notification_id, user_id]
        );

        await connection.execute("DELETE FROM trip_invitations WHERE status='DECLINED'");

        await connection.commit();

        res.status(200).json({
            message: "Invitation deny successfully"
        });

    } catch (error) {
        await connection.rollback();
        console.error(error);
        res.status(500).json({ message: "Server error" });
    } finally {
        connection.release();
    }
})





// @ This is for get the trip expenses
app.get("/get_trip_expenses", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { trip_id } = req.query;

        if (!trip_id)
            return res.status(400).json({ message: "trip_id is required" });

        connection.beginTransaction();

        const [expenses] = await connection.execute(
            `select 
        e.expense_id, e.amount, e.expense_date, e.description,
        ec.category_name,
        u.name from expenses 
        e join expense_category ec 
        on ec.category_id=e.category_id join users u on u.user_id= e.paid_by 
        where e.trip_id = ?`, [trip_id]);

        const response = expenses.map(expense => {
            return {
                expense_id: expense.expense_id,
                amount: parseFloat(expense.amount),
                expense_date: new Date(expense.expense_date).toLocaleString("en-IN", {
                    day: "2-digit",
                    month: "short",
                    year: "numeric",
                }),
                description: expense.description,
                category_name: expense.category_name,
                name: expense.name
            }
        })
        console.log(response)
        res.status(200).json({
            status: "success",
            code: 200,
            data: response
        });

        connection.commit();

    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Server error" });
    }
    finally {
        connection.release();
    }
})


app.post("/delete_expense", async (req, res) => {
    try {
        console.log("Delete expense called")
        const { expense_id } = req.body;
        await pool.execute("DELETE FROM expenses WHERE expense_id = ?",
            [expense_id]);


        res.status(200).json({
            message: "Expense deleted successfully"
        })

    } catch (error) {
        console.log(error)
        res.status(500).json({
            message: "server error"
        })
    }
})

app.post("/delete_trip", async (req, res) => {
    try {
        console.log("Delete trip called")
        const { trip_id, user_id } = req.body;

        const [user_row] = await pool.execute("SELECT created_by FROM trips WHERE trip_id =?", [trip_id]);
        if (user_row[0].created_by != user_id) {
            return res.status(400).json({
                message: "Created user only can delete the trip"
            })
        }

        await pool.execute("DELETE FROM trips WHERE trip_id = ?",
            [trip_id]);


        res.status(200).json({
            message: "Trip deleted successfully"
        })

    } catch (error) {
        console.log(error)
        res.status(500).json({
            message: "server error"
        })
    }
})



app.post("/update_expense", async (req, res) => {
    try {
        console.log("update expense called")

        const { expense_id, amount, category, description } = req.body;

        if (!expense_id || !amount || !category || !description)
            return res.status(400).json({
                message: "All fields are required"
            })


        await pool.execute("UPDATE expenses SET amount = ?, category_id = ?, description = ? WHERE expense_id = ?",
            [amount, Number(category), description, expense_id])


        return res.status(200).json({
            message: "Expense Updated successfully"
        })

    } catch (error) {
        console.log(error)
        res.status(500).json({
            message: "server error"
        })
    }

})


app.post("/update_trip", async (req, res) => {
    try {
        const { trip_id, trip_name, city_name, start_date, end_date, image_url } = req.body;

        if (!trip_id || !trip_name || !city_name || !start_date || !end_date || !image_url) {
            return res.status(400).json({
                message: "All fields are required"
            });
        }

        const startDateObj = new Date(start_date);
        const endDateObj = new Date(end_date);

        if (isNaN(startDateObj) || isNaN(endDateObj)) {
            return res.status(400).json({
                message: "Invalid date format"
            });
        }

        if (startDateObj > endDateObj) {
            return res.status(400).json({
                message: "End date must be after start date"
            });
        }

        const formatDate = (date) => date.toISOString().split("T")[0];

        await pool.execute(
            `UPDATE trips 
             SET trip_name = ?, 
                 city_name = ?, 
                 image_src = ?, 
                 start_date = ?, 
                 end_date = ? 
             WHERE trip_id = ?`,
            [
                trip_name,
                city_name,
                image_url,
                formatDate(startDateObj),
                formatDate(endDateObj),
                trip_id
            ]
        );

        return res.status(200).json({
            message: "Trip Updated successfully"
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: "Server error"
        });
    }
});





//@ Get trip vehicles
app.get("/get_trip_vehicles", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { trip_id } = req.query;

        if (!trip_id)
            return res.status(400).json({ message: "trip_id is required" });

        const [vehicles] = await connection.execute(
            `SELECT * FROM vehicles WHERE trip_id = ?`,
            [trip_id]
        );

        const response = [];

        for (let vehicle of vehicles) {

            const [seats] = await connection.execute(
                `SELECT 
                    s.seat_id, 
                    s.seat_number, 
                    s.user_id,
                    u.name,
                    u.email,
                    u.profile_img,
                    r.role_name
                FROM seats s
                LEFT JOIN users u 
                    ON s.user_id = u.user_id
                LEFT JOIN user_roles ur 
                    ON ur.user_id = s.user_id 
                    AND ur.trip_id = ?
                LEFT JOIN roles r 
                    ON r.role_id = ur.role_id
                WHERE s.vehicle_id = ?
                ORDER BY s.seat_number ASC`,
                [trip_id, vehicle.vehicle_id]
            );

            response.push({
                vehicle_id: Number(vehicle.vehicle_id),
                vehicle_name: vehicle.vehicle_name,
                ac_non_ac: vehicle.ac_non_ac,
                seating_capacity: String(vehicle.seating_capacity),
                driver_mobile: vehicle.driver_mobile,
                seats: seats.map(seat => ({
                    seat_id: Number(seat.seat_id),
                    seat_number: seat.seat_number,
                    user_id: seat.user_id ? String(seat.user_id) : "EMPTY",
                    user_profile: seat.profile_img || null,
                    user_name: seat.name || null,
                    user_email: seat.email || null,
                    user_role: seat.role_name || null
                }))
            });
        }

        res.status(200).json({
            status: "success",
            code: 200,
            data: response
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Server error" });
    } finally {
        connection.release();
    }
});



//@ This is used to create the notifications
async function create_notification(connection, { trip_id, type_code, message, receiver_ids, sender_id }) {
    try {

        console.log("NOTIFICATION DETAILS : " + trip_id, type_code, message, receiver_ids, sender_id)

        //@ Get type_id
        const [typeRows] = await connection.execute(
            `SELECT type_id FROM notification_types WHERE type_code = ? LIMIT 1`, [type_code]
        );

        if (typeRows.length === 0) {
            throw new Error("Invalid notification type_code");
        }

        const type_id = typeRows[0].type_id;

        //@ Insert into notifications
        const [result] = await connection.execute(
            `INSERT INTO notifications (trip_id, type_id, message, notify_time)
           VALUES (?, ?, ?, NOW())`, [trip_id, type_id, message]
        );

        const notification_id = result.insertId;

        //@ Insert into notification_users
        for (const receiver_id of receiver_ids) {
            await send_notification_to_user(connection, message, sender_id, receiver_id)

            await connection.execute(
                `INSERT INTO notification_users (notification_id, user_id, is_read, sender_id)
             VALUES (?, ?, 0,?)`, [notification_id, receiver_id, sender_id]
            );
        }
    } catch (error) {
        console.log(error);
        throw error;
    }
}

//@ This is used to get the particular member notifiactions
app.get("/get_member_notifications", async (req, res) => {
    console.log("notification called")
    const { user_id } = req.query;
    if (!user_id)
        return res.status(400).json({ message: "Used is required" })
    try {


        const [notifications] = await pool.execute(
            `SELECT
                n.notification_id, 
                n.trip_id, 
                n.message, 
                n.notify_time, 
                nu.is_read, 
                nu.read_at, 
                nt.type_code,
                u.name AS sender_name,
                u.profile_img AS sender_profile
            FROM notifications n
            JOIN notification_users nu 
                ON nu.notification_id = n.notification_id 
            JOIN notification_types nt 
                ON nt.type_id = n.type_id 
            JOIN users u 
                ON u.user_id = nu.sender_id
            WHERE nu.user_id = ?
            ORDER BY n.notify_time DESC`,
            [user_id]
        );



        return res.status(200).json({
            status: "success",
            code: 200,
            data: notifications.map(notification => ({
                notification_id: String(notification.notification_id),
                trip_id: String(notification.trip_id),
                message: notification.message,
                notify_time: new Date(notification.notify_time)
                    .toLocaleString("en-IN", {
                        day: "2-digit",
                        month: "short",
                        year: "numeric",
                    }),
                type_code: notification.type_code,
                sender_profile: notification.sender_profile
            }))
        });

    } catch (error) {
        console.log(error)
        res.status(500).json({ message: "Server error" });
    }
})



app.get("/get_trip_rooms", async (req, res) => {
    const connection = await pool.getConnection();
    const { trip_id } = req.query;
    try {

        const [rooms] = await connection.execute("SELECT * FROM rooms WHERE trip_id = ?", [trip_id]);
        const response = [];

        for (let room of rooms) {
            const [members] = await connection.execute(
                `SELECT 
                    ra.assignment_id,
                    u.profile_img,
                    u.user_id,
                    u.name,
                    u.email
                 FROM room_assignments ra
                 JOIN users u 
                    ON ra.user_id = u.user_id
                 WHERE ra.room_id = ?`,
                [room.room_id]
            );



            response.push({
                room_id: Number(room.room_id),
                room_number: room.room_number,
                room_type: room.room_type,
                capacity: Number(room.max_capacity),
                hotel_name: room.hotel_name,
                total_assigned: members.length,
                available_space: room.max_capacity - members.length,
                occupied_count: members.length,
                room_members: members.map(member =>
                ({
                    profile: member.profile_img,
                    user_id: Number(member.user_id),
                    name: member.name,
                    email: member.email

                })),

            });
        }

        res.status(200).json({
            status: "success",
            code: 200,
            data: response
        });
    } catch (error) {
        res.status(500).json({ message: "Server error" });
    } finally {
        connection.release();
    }
})



app.post("/add_expense", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { trip_id, amount, paid_by, category, description } = req.body;


        if (!trip_id || !amount || !paid_by || !category || !description)
            return res.status(400).json({ message: "All filed are required" });

        await connection.beginTransaction();

        const category_id = Number(category);

        await connection.execute('INSERT INTO expenses(trip_id, amount, paid_by, category_id, description) VALUES (?,?,?,?,?)', [trip_id, amount, paid_by, category_id, description]);
        await connection.commit();
        res.status(200).json({
            message: "Expense added successfully"
        });


    } catch (error) {
        await connection.rollback();
        res.status(500).json({ message: "server error" })
    }
    finally {
        connection.release();
    }
})





app.post("/add_room", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { name, room_number, room_type, capacity, trip_id } = req.body;


        if (!trip_id || !name || !room_number || !room_type || !capacity)
            return res.status(400).json({ message: "All filed are required" });

        await connection.beginTransaction();

        console.log(name, room_number, room_type, capacity, trip_id)

        await connection.execute(
            "INSERT INTO rooms (trip_id, hotel_name, room_number, room_type, max_capacity) VALUES (?, ?, ?, ?, ?)",
            [trip_id, name, room_number, room_type, capacity]
        );
        await connection.commit();

        res.status(200).json({
            message: "Room added successfully"
        });


    } catch (error) {
        await connection.rollback();
        res.status(500).json({ message: "server error" })
    }
    finally {
        connection.release();
    }
})


app.post("/add_vehicle", async (req, res) => {
    const connection = await pool.getConnection();

    try {
        const { trip_id, vehicle_name, total_seats, driver_mobile, ac_non_ac } = req.body;

        console.log("Add vehicle called");
        console.log("Vehicle para meter : " + trip_id, vehicle_name, total_seats, driver_mobile, ac_non_ac);

        if (!trip_id || !vehicle_name || !total_seats || !driver_mobile || !ac_non_ac)
            return res.status(400).json({ message: "All filed are required" });

        await connection.beginTransaction();


        const [vehicleResult] = await connection.execute(
            `INSERT INTO vehicles(trip_id, vehicle_name, seating_capacity, ac_non_ac, driver_mobile) 
            VALUES (?,?,?,?,?)`,
            [trip_id, vehicle_name, total_seats, ac_non_ac, driver_mobile]
        );
        // await connection.execute('INSERT INTO vehicles(trip_id, vehicle_name, seating_capacity, ac_non_ac, driver_mobile) VALUES (?,?,?,?,?)', [trip_id, vehicle_name, total_seats, ac_non_ac, driver_mobile]);

        const vehicle_id = vehicleResult.insertId;

        //@ create seats for the vehicle
        const seatValues = [];

        console.log("Seats : " + seatValues);
        for (let i = 1; i <= total_seats; i++) {
            seatValues.push([vehicle_id, `S${i}`, null]);
        }

        await connection.query(
            `INSERT INTO seats (vehicle_id, seat_number, user_id) VALUES ?`,
            [seatValues]
        );


        await connection.commit();
        res.status(200).json({
            message: "Vehicle added successfully"
        });


    } catch (error) {
        await connection.rollback();
        res.status(500).json({ message: "server error" })
    }
    finally {
        connection.release();
    }
})

app.post("/assign_vehicle_seat", async (req, res) => {
    const connection = await pool.getConnection();

    try {
        const { seat_id, userId, vehicle_id, trip_id } = req.body;
        let user_id = parseInt(userId);
        console.log(seat_id, user_id, vehicle_id || !trip_id);
        if (!seat_id || !user_id || !vehicle_id)
            return res.status(400).json({ message: "Missing required fields" });
        await connection.beginTransaction();
        const [seatRows] = await connection.execute("SELECT * FROM seats WHERE seat_id = ? AND vehicle_id = ? FOR UPDATE", [seat_id, vehicle_id]);
        if (seatRows.length === 0) {
            await connection.rollback();
            return res.status(404).json({ message: "Seat not found for the specified vehicle" });
        }
        const [occupiedSeats] = await connection.execute("SELECT * FROM seats WHERE seat_id = ? AND user_id IS NOT NULL", [seat_id]);
        if (occupiedSeats.length > 0) {
            await connection.rollback();
            return res.status(400).json({ message: "Seat is already assigned to another user" });
        }
        // Remove previous seat of this user in same trip vehicle
        await connection.execute(
            `UPDATE seats s
            JOIN vehicles v ON s.vehicle_id = v.vehicle_id
            SET s.user_id = NULL
            WHERE s.user_id = ? AND v.trip_id = ?`,
            [user_id, trip_id]
        );
        await connection.execute("UPDATE seats SET user_id = ? WHERE seat_id = ?", [user_id, seat_id])
        connection.commit()
        res.status(200).json({ message: "Seat assigned successfully" });
    } catch (error) {
        console.log(error);
        res.status(500).json({ message: "server error" })
    }
    finally {
        connection.release();
    }
})


app.post("/add_safety_contact", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { contact_name, emergency_mobile_num, trip_id } = req.body;


        if (!contact_name || !emergency_mobile_num || !trip_id)
            return res.status(400).json({ message: "All filed are required" });

        await connection.beginTransaction();

        console.log(contact_name, emergency_mobile_num, trip_id)



        await connection.execute(
            "INSERT INTO safety (contact_name, emergency_mobile_num, trip_id) VALUES (?, ?, ?)",
            [contact_name, emergency_mobile_num, trip_id]
        );

        await connection.commit();

        res.status(200).json({
            message: "Safety added successfully"
        });


    } catch (error) {
        await connection.rollback();
        res.status(500).json({ message: "server error" })
    }
    finally {
        connection.release();
    }
})




app.post("/emergency", async (req, res) => {
    const connection = await pool.getConnection();
    let { trip_id, user_id, message } = req.body
    try {
        console.log("Emergency data :" + trip_id, user_id, message + trip_id, user_id, message);
        await connection.beginTransaction();
        const [user_data] = await connection.execute("SELECT email,name FROM users WHERE user_id =?", [user_id])
        const { email, name } = user_data[0]
        console.log("Email name " + email, name)
        await send_emergency_alert(connection, trip_id, message, user_id)
        // await send_msg(connection, email, name, message, trip_id);
        res.status(200).send("Message sent successfully");
    } catch (error) {
        res.status(500).send("Failed to send message");
    }
});



app.post("/add_itinerary", async (req, res) => {
    console.log("one time onle called")
    const connection = await pool.getConnection();

    try {
        const { trip_id, day, start_time, end_time, description } = req.body;

        if (!trip_id || !day || !start_time || !end_time || !description) {
            return res.status(400).json({
                status: "error",
                message: "All fields are required"
            });
        }

        // Extract number from "Day 1"
        const dayNumberMatch = day.match(/\d+/);

        if (!dayNumberMatch) {
            return res.status(400).json({
                status: "error",
                message: "Invalid day format. Use 'Day 1'"
            });
        }

        const day_number = parseInt(dayNumberMatch[0]);

        // Convert 12hr tp  24hr
        const convertTo24HourFormat = (time12h) => {
            const [time, modifier] = time12h.split(" ");
            let [hours, minutes] = time.split(":");

            hours = parseInt(hours);
            minutes = parseInt(minutes);

            if (modifier === "PM" && hours !== 12) hours += 12;
            if (modifier === "AM" && hours === 12) hours = 0;

            return `${hours.toString().padStart(2, "0")}:${minutes
                .toString()
                .padStart(2, "0")}:00`;
        };

        const formattedStart = convertTo24HourFormat(start_time);
        const formattedEnd = convertTo24HourFormat(end_time);

        if (formattedStart >= formattedEnd) {
            return res.status(400).json({
                status: "error",
                message: "End time must be greater than start time"
            });
        }

        await connection.beginTransaction();

        // Get itinerary_id using trip_id + day_number
        const [rows] = await connection.execute(
            `SELECT itinerary_id 
             FROM itinerary 
             WHERE trip_id = ? AND day_number = ?`,
            [trip_id, day_number]
        );

        if (rows.length === 0) {
            await connection.rollback();
            return res.status(404).json({
                status: "error",
                message: "Invalid day selected"
            });
        }

        const itineraryId = rows[0].itinerary_id;

        await connection.execute(
            `INSERT INTO itinerary_details
             (itinerary_id, start_time, end_time, description)
             VALUES (?, ?, ?, ?)`,
            [itineraryId, formattedStart, formattedEnd, description]
        );

        await connection.commit();

        res.status(201).json({
            status: "success",
            message: "Itinerary added successfully"
        });

    } catch (error) {
        await connection.rollback();
        console.error("Add itinerary error:", error);
        res.status(500).json({
            status: "error",
            message: "Server error"
        });
    } finally {
        connection.release();
    }
});



//@ Get full itinerary for a trip
app.get("/get_itinerary", async (req, res) => {
    try {
        const { trip_id } = req.query;

        if (!trip_id) {
            return res.status(400).json({
                status: "error",
                message: "trip_id is required"
            });
        }

        const [rows] = await pool.execute(
            `SELECT 
                i.itinerary_id,
                i.day_number,
                i.itinerary_date,
                d.detail_id,
                d.start_time,
                d.end_time,
                d.description
             FROM itinerary i
             LEFT JOIN itinerary_details d
             ON i.itinerary_id = d.itinerary_id
             WHERE i.trip_id = ?
             ORDER BY i.itinerary_date ASC, d.start_time ASC`,
            [trip_id]
        );


        const [day_rows] = await pool.execute(
            `SELECT day_number
         FROM itinerary
         WHERE trip_id = ?
         ORDER BY itinerary_date ASC`,
            [trip_id]
        );


        // Convert 24hr to 12hr
        const formatTime = (time) => {
            if (!time) return null;

            const [hour, minute] = time.split(":");
            let hours = parseInt(hour);
            const ampm = hours >= 12 ? "PM" : "AM";

            hours = hours % 12;
            hours = hours ? hours : 12;

            return `${hours.toString().padStart(2, "0")}:${minute} ${ampm}`;
        };

        // Format date to Thursday, October 12
        const formatDate = (date) => {
            const d = new Date(date);
            d.setMinutes(d.getMinutes() + d.getTimezoneOffset());
            return d.toLocaleDateString("en-US", {
                weekday: "long",
                month: "long",
                day: "numeric"
            });
        };

        const grouped = {};

        rows.forEach(row => {

            if (!grouped[row.itinerary_id]) {
                grouped[row.itinerary_id] = {
                    itinerary_id: row.itinerary_id,
                    day_number: "DAY " + row.day_number,
                    date: formatDate(row.itinerary_date),
                    itinerary_data: []
                };
            }

            if (row.detail_id) {
                grouped[row.itinerary_id].itinerary_data.push({
                    detail_id: row.detail_id,
                    start_time: formatTime(row.start_time),
                    end_time: formatTime(row.end_time),
                    description: row.description
                });
            }
        });

        res.json({
            status: "success",
            data: Object.values(grouped)
        });

    } catch (error) {
        console.error("Get itinerary error:", error);
        res.status(500).json({
            status: "error",
            message: "Internal server error"
        });
    }
});


app.post("/delete_itinerary_data", async (req, res) => {
    try {
        console.log("Delete room itinerary called")
        const { itinerary_id, detail_id } = req.body;
        console.log("Delete itinerary data : " + itinerary_id, detail_id)
        await pool.execute("DELETE FROM itinerary_details WHERE itinerary_id = ? AND detail_id = ?",
            [itinerary_id, detail_id]);


        res.status(200).json({
            message: "Itinerary data deleted successfully"
        })

    } catch (error) {
        console.log(error)
        res.status(500).json({
            message: "server error"
        })
    }
    res.status(200).json({
        message: "Itinerary data deleted successfully"
    })
})


app.post("/create_poll", async (req, res) => {
    const connection = await pool.getConnection();

    try {
        const { trip_id, question, description, poll_type, created_by, option_one, option_two } = req.body;

        console.log("create poll called")
        console.log(trip_id, question, description, poll_type, created_by, option_one, option_two)
        if (!question || !option_one || !option_two) {
            return res.status(400).json({
                status: "error",
                message: "Question and both options are required"
            });
        }


        let pollType = poll_type.toUpperCase();

        let poll_image = ""

        if (pollType == "FOOD")
            poll_image = "https://menakar-omstudio-dev-assets.zohostratus.in/food.jpg";
        else if (pollType == "ROOM")
            poll_image = "https://menakar-omstudio-dev-assets.zohostratus.in/room.jpg";
        else if (pollType == "VEHICLE")
            poll_image = "https://res.cloudinary.com/durykcmfs/image/upload/v1772394479/a1mrioabicmvvn8fimo0.png";
        else if (pollType == "GENERAL")
            poll_image = "https://menakar-omstudio-dev-assets.zohostratus.in/other.jpg"
        else if (pollType == "ACTIVITY")
            poll_image = "https://menakar-omstudio-dev-assets.zohostratus.in/others.jpg"


        await connection.beginTransaction();

        const [pollResult] = await connection.execute(
            `INSERT INTO trip_polls 
            (trip_id, question, description, poll_type, created_by, poll_image)
            VALUES (?, ?, ?, ?, ?,?)`,
            [trip_id, question, description, pollType, created_by, poll_image]
        );

        const poll_id = pollResult.insertId;

        await connection.execute(
            `INSERT INTO trip_poll_options (poll_id, option_text)
             VALUES (?, ?)`,
            [poll_id, option_one]
        );

        await connection.execute(
            `INSERT INTO trip_poll_options (poll_id, option_text)
             VALUES (?, ?)`,
            [poll_id, option_two]
        );

        await connection.commit();

        res.status(201).json({
            status: "success",
            message: "Poll created successfully",
            poll_id
        });

    } catch (error) {
        console.log(error);
        await connection.rollback();
        res.status(500).json({
            status: "error",
            message: error.message
        });
    } finally {
        connection.release();
    }
});


app.post("/delete_poll", async (req, res) => {
    try {
        console.log("Delete poll  called")
        const { poll_id } = req.body;

        await pool.execute("DELETE FROM trip_polls WHERE poll_id = ?",
            [poll_id]);

        res.status(200).json({
            message: "Poll deleted successfully"
        })

    } catch (error) {
        console.log(error)
        res.status(500).json({
            message: "server error"
        })
    }
    res.status(200).json({
        message: "Poll deleted successfully"
    })
})

app.post("/vote_poll", async (req, res) => {
    try {
        const { poll_id, option_id, user_id } = req.body;

        const [rows] = await pool.execute(
            'SELECT * FROM trip_poll_votes WHERE poll_id = ? AND user_id = ?',
            [poll_id, user_id]
        );

        if (rows.length > 0) {
            await pool.execute("DELETE FROM trip_poll_votes WHERE poll_id = ? AND user_id = ?", [poll_id, user_id]
            );
        }

        await pool.execute(
            `INSERT INTO trip_poll_votes (poll_id, option_id, user_id)
             VALUES (?, ?, ?)`,
            [poll_id, option_id, user_id]
        );

        res.json({
            status: "success",
            message: "Vote recorded"
        });

    } catch (error) {
        res.status(400).json({
            status: "error",
            message: "Already voted or invalid data"
        });
    }
});


// // @ This is for get the trip polls
// app.get("/get_trip_polls", async (req, res) => {
//     const connection = await pool.getConnection();
//     try {
//         const { trip_id, user_id } = req.query;

//         console.log("get_trip_polls called using trip id : " + trip_id);

//         if (!trip_id)
//             return res.status(400).json({ message: "trip_id is required" });

//         await connection.beginTransaction();



//         const [polls] = await connection.execute(
//             `select u.name, tp.* from trip_polls tp join users u on u.user_id=tp.created_by where trip_id=?`,
//             [trip_id]
//         );

//         const response = [];


//         for (let poll of polls) {
//             const [options] = await connection.execute(
//                 `SELECT 
//                     po.option_id,
//                     po.option_text,
//                     COUNT(pv.vote_id) AS vote_count,
//                     MAX(CASE WHEN pv.user_id = ? THEN 1 ELSE 0 END) AS status
//                     FROM trip_poll_options po
//                     LEFT JOIN trip_poll_votes pv
//                     ON po.option_id = pv.option_id
//                     WHERE po.poll_id = ?
//                     GROUP BY po.option_id`,
//                 [user_id, poll.poll_id]
//             );
//             let total_votes = 0;

//             const formattedOptions = options.map(option => {
//                 total_votes += option.vote_count;

//                 return {
//                     option_id: Number(option.option_id),
//                     option_text: option.option_text,
//                     vote_count: Number(option.vote_count),
//                     status: option.status
//                 };
//             });

//             response.push({
//                 poll_id: Number(poll.poll_id),
//                 question: poll.question,
//                 description: poll.description,
//                 poll_type: poll.poll_type,
//                 created_by: Number(poll.created_by),
//                 created_user_name: poll.name,
//                 created_at: poll.created_at,
//                 total_votes: total_votes,
//                 poll_image: poll.poll_image,
//                 options: formattedOptions
//             });
//         }

//         await connection.commit();

//         res.status(200).json({
//             status: "success",
//             code: 200,
//             data: response
//         });

//     } catch (error) {
//         console.error(error);
//         await connection.rollback();
//         res.status(500).json({ message: "Server error" });
//     } finally {
//         connection.release();
//     }
// });

app.get("/get_trip_polls", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { trip_id, user_id } = req.query;

        if (!trip_id)
            return res.status(400).json({ message: "trip_id is required" });

        await connection.beginTransaction();

        const [polls] = await connection.execute(
            `SELECT u.name, tp.* 
             FROM trip_polls tp
             JOIN users u ON u.user_id = tp.created_by
             WHERE tp.trip_id = ?`,
            [trip_id]
        );

        const response = [];

        for (let poll of polls) {

            /* ---------------- OPTIONS + COUNTS ---------------- */
            const [options] = await connection.execute(
                `SELECT 
                    po.option_id,
                    po.option_text,
                    COUNT(pv.vote_id) AS vote_count,
                    MAX(CASE WHEN pv.user_id = ? THEN 1 ELSE 0 END) AS status
                 FROM trip_poll_options po
                 LEFT JOIN trip_poll_votes pv
                        ON po.option_id = pv.option_id
                 WHERE po.poll_id = ?
                 GROUP BY po.option_id`,
                [user_id, poll.poll_id]
            );

            let total_votes = 0;
            options.forEach(o => total_votes += o.vote_count);

            const formattedOptions = options.map(option => {
                const percentage =
                    total_votes === 0
                        ? 0
                        : Math.round((option.vote_count / total_votes) * 100);

                return {
                    option_id: Number(option.option_id),
                    option_text: option.option_text,
                    vote_count: Number(option.vote_count),
                    percentage,
                    status: option.status === 1
                };
            });

            /* ---------------- RESULT (WHO VOTED WHAT) ---------------- */
            const [resultRows] = await connection.execute(
                `
                SELECT 
                    u.user_id,
                    u.name AS user_name,
                    u.profile_img,
                    r.role_name,
                    o.option_text AS selected_option,
                    v.voted_at
                FROM trip_poll_votes v
                JOIN users u ON v.user_id = u.user_id
                JOIN trip_poll_options o ON v.option_id = o.option_id
                JOIN user_roles ur 
                        ON ur.user_id = u.user_id 
                        AND ur.trip_id = ?
                JOIN roles r ON r.role_id = ur.role_id
                WHERE v.poll_id = ?
                ORDER BY v.voted_at DESC
                `,
                [poll.trip_id, poll.poll_id]
            );

            const formattedResults = resultRows.map(row => ({
                user_id: Number(row.user_id),
                user_name: row.user_name,
                profile_img: row.profile_img,
                role_name: row.role_name,
                selected_option: row.selected_option,
                voted_at: row.voted_at
            }));

            /* ---------------- FINAL PUSH ---------------- */
            response.push({
                poll_id: Number(poll.poll_id),
                question: poll.question,
                description: poll.description,
                poll_type: poll.poll_type,
                created_by: Number(poll.created_by),
                created_user_name: poll.name,
                created_at: poll.created_at,
                poll_image: poll.poll_image,

                total_votes,
                options: formattedOptions,
                results: formattedResults
            });
        }

        await connection.commit();

        res.status(200).json({
            status: "success",
            data: response
        });

    } catch (error) {
        console.error(error);
        await connection.rollback();
        res.status(500).json({ message: "Server error" });
    } finally {
        connection.release();
    }
});


app.get("/show_poll_result", async (req, res) => {
    try {
        const { poll_id } = req.query;

        if (!poll_id) {
            return res.status(400).json({
                message: "poll_id is required"
            });
        }

        const [results] = await pool.execute(
            `
            SELECT 
                u.user_id,
                u.name AS user_name,
                u.profile_img,
                r.role_name,
                o.option_text AS selected_option,
                v.voted_at
            FROM trip_poll_votes v
            JOIN users u 
                ON v.user_id = u.user_id
            JOIN trip_poll_options o 
                ON v.option_id = o.option_id
            JOIN trip_polls p
                ON v.poll_id = p.poll_id
            JOIN user_roles ur
                ON ur.user_id = u.user_id 
                AND ur.trip_id = p.trip_id
            JOIN roles r
                ON r.role_id = ur.role_id
            WHERE v.poll_id = ?
            ORDER BY v.voted_at DESC
            `,
            [poll_id]
        );

        return res.json({
            status: "success",
            data : results
        });

    } catch (error) {
        return res.status(500).json({
            message: "Server error"
        });
    }
});


app.post("/assign_room_member", async (req, res) => {
    const connection = await pool.getConnection();
    try {
        const { room_id, trip_id, email } = req.body;
        console.log(room_id, trip_id, email)
        if (!room_id || !trip_id || !email) {
            return res.status(400).json({
                status: "error",
                message: "room_id, trip_id and email are required"
            });
        }

        // // Generate profile initials
        // let profile = email
        //     .split("@")[0]
        //     .split(".")
        //     .map(word => word[0])
        //     .join("")
        //     .toUpperCase();

        //@ Check user exists
        const [users] = await connection.execute(
            'SELECT user_id FROM users WHERE email = ?',
            [email]
        );





        if (users.length === 0) {
            return res.status(404).json({
                status: "error",
                message: "User not found"
            });
        }
        const user_profile = users[0].profile_img || "https://nanthar-omstudio-dev-assets.zohostratus.in/user.png";

        const userId = users[0].user_id;

        await connection.execute("DELETE FROM room_assignments WHERE trip_id =? AND user_id=?", [trip_id, userId]);

        //@ Insert room assignment
        await connection.execute(
            `INSERT INTO room_assignments
        (room_id, trip_id, user_id, profile)
        VALUES (?, ?, ?, ?)`,
            [room_id, trip_id, userId, user_profile]
        );

        res.json({
            status: "success",
            message: "Member assigned to room successfully"
        });

    } catch (error) {
        res.status(500).json({
            status: "error",
            message: error.message
        });
    } finally {
        connection.release();
    }
});





app.post("/delete_room_member", async (req, res) => {
    try {
        console.log("Delete room member called")
        const { room_id, user_id } = req.body;
        await pool.execute("DELETE FROM room_assignments WHERE room_id = ? AND user_id = ?",
            [room_id, user_id]);


        res.status(200).json({
            message: "Member deleted successfully"
        })

    } catch (error) {
        console.log(error)
        res.status(500).json({
            message: "server error"
        })
    }
})

async function getTripNameById(connection, trip_id) {
    try {
        const [rows] = await connection.execute(
            `SELECT trip_name FROM trips WHERE trip_id = ? LIMIT 1`, [trip_id]
        );

        if (rows.length === 0) {
            return res.status(400).json({
                status: "error",
                message: "Trip not found"
            });
        }

        return rows[0].trip_name;

    } catch (error) {
        throw error;
    }
};


async function get_all_email_by_trip_id(trip_id) {
    const [rows] = await pool.execute(
        `SELECT u.email 
         FROM trip_members tm 
         JOIN users u ON tm.user_id = u.user_id 
         WHERE tm.trip_id = ?`,
        [trip_id]
    );

    if (!rows.length) {
        return res.status(400).json({
            status: "error",
            message: "No users found in this trip"
        });
    }

    return rows;
}


async function send_notification_to_user(connection, message, sender_user_id, receiver_user_id) {

    const [senderRows] = await connection.execute(
        `SELECT name, email FROM users WHERE user_id = ?`,
        [sender_user_id]
    );

    if (!senderRows.length) {
        return res.status(400).json({
            status: "error",
            message: "Sender not found"
        });
    }

    const [receiverRows] = await connection.execute(
        `SELECT name, email FROM users WHERE user_id = ?`,
        [receiver_user_id]
    );

    if (!receiverRows.length) {
        return res.status(400).json({
            status: "error",
            message: "Receiver not found"
        });
    }

    const sender = senderRows[0];
    const receiver_email = receiverRows[0].email
    const formattedMessage = `

Message:
${message}

Sender Details:
Name  : ${sender.name}
Email : ${sender.email}
`;
    await send_msg_to_cliq(receiver_email, formattedMessage);

}

async function send_emergency_alert(connection, trip_id, message, sender_user_id) {
    try {

        // Get sender details
        const [senderRows] = await connection.execute(
            `SELECT name, email FROM users WHERE user_id = ?`,
            [sender_user_id]
        );

        if (!senderRows.length) {
            throw new Error("Sender not found");
        }

        const sender = senderRows[0];

        // Get all receiver emails
        const receiver_emails = await get_all_email_by_trip_id(trip_id);

        // Loop and send message
        for (const user of receiver_emails) {

            const formattedMessage = `
===============================
🚨 EMERGENCY ALERT
===============================

Message:
${message}

Sender Details:
Name  : ${sender.name}
Email : ${sender.email}
`;

            await send_msg_to_cliq(user.email, formattedMessage);
        }

    } catch (error) {
        console.error("Emergency Alert Error:", error.message);
    }
}

async function send_msg_to_cliq(email, message) {
    const response = await axios.post(
        `https://cliq.zoho.in/api/v2/bots/trippilot/incoming?zapikey=1001.e88a8fb095559e776b289ea499ddee69.701f5d2360f0fdae7743e853ace4445d`,
        {
            email: email,
            message: message
        },
        {
            headers: {
                "Content-Type": "application/json"
            }
        }
    );
    console.log("sos response :" + response);

    console.log("Message sent to:", email);
}



// async function get_all_email_by_trip_id(trip_id) {
//     const [rows] = await connection.execute(
//         `SELECT u.email 
//          FROM trip_members tm 
//          JOIN users u ON tm.user_id = u.user_id 
//          WHERE tm.trip_id = ?`,
//         [trip_id]
//     );

//     if (!rows.length) {
//         throw new Error("No users found in this trip");
//     }

//     return rows; // [{email: "a@gmail.com"}, {email: "b@gmail.com"}]
// }


// async function send_emergency_alert(trip_id, message, sender_user_id) {
//     try {

//         // Get sender details
//         const [senderRows] = await connection.execute(
//             `SELECT name, email FROM users WHERE user_id = ?`,
//             [sender_user_id]
//         );

//         if (!senderRows.length) {
//             throw new Error("Sender not found");
//         }

//         const sender = senderRows[0];

//         // Get all receiver emails
//         const receiver_emails = await get_all_email_by_trip_id(trip_id);

//         // Loop and send message
//         for (const user of receiver_emails) {

//             const formattedMessage = `
// ===============================
// 🚨 EMERGENCY ALERT
// ===============================

// Message:
// ${message}

// Sender Details:
// Name  : ${sender.name}
// Email : ${sender.email}
// `;

//             await send_msg_to_cliq(user.email, formattedMessage);
//         }

//     } catch (error) {
//         console.error("Emergency Alert Error:", error.message);
//     }
// }

// async function send_msg_to_cliq(email, message) {
//     const response = await axios.post(
//         `https://cliq.zoho.in/api/v2/bots/trippilot/incoming?zapikey=YOUR_ZAPI_KEY`,
//         {
//             email: email,
//             message: message
//         },
//         {
//             headers: {
//                 "Content-Type": "application/json"
//             }
//         }
//     );

//     console.log("Message sent to:", email);
// }




// async function send_emergency_alert(trip_id, message,user_id) {
//     const receiver_emails = await get_all_email_by_trip_id(trip_id);
//     for(const email of receiver_emails){
//         const formattedMessage = `
// ===============================
// 🚨 EMERGENCY ALERT
// ===============================

// Message:
// ${message}

// Sender Details:
// Name  : ${name}
// Email : ${email}
// `;
//     }
//     send_msg_to_cliq(formattedMessage, user.email);
// }

// async function send_msg(email, name, message, trip_id, receiver_email) {
//     try {

//         for (const user of receiver_email) {
//             console.log(user.email)

//             const formattedMessage = `
// ===============================
// 🚨 EMERGENCY ALERT
// ===============================

// Message:
// ${message}

// Sender Details:
// Name  : ${name}
// Email : ${email}
// `;

//             send_msg_to_cliq(user.email, formattedMessage);
//         }
//     } catch (error) {
//         console.error("Full Error:", error.response?.data || error.message);
//     }
// }



// //@ This is for the send message in cliq
// async function send_msg_to_cliq(email, message) {
//     const response = await axios.post(`https://cliq.zoho.in/api/v2/bots/trippilot/incoming?zapikey=1001.e88a8fb095559e776b289ea499ddee69.701f5d2360f0fdae7743e853ace4445d`,
//         {
//             "email": email,
//             "message": message
//         },
//         {
//             headers: {
//                 "Content-Type": "application/json"
//             }
//         }
//     );
//     console.log(response)
// }



app.listen(PORT, () => {
    console.log("Server running on https://trip-pilot-3000.zcodecorp.in");
});

