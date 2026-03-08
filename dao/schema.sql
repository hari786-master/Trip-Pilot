-- DROP DATABASE IF NOT EXISTS trip_management_system;
CREATE DATABASE IF NOT EXISTS trip_management_system;

USE trip_management_system;


-- USERS TABLE (It contains all the user details in this app)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    email VARCHAR(200) NOT NULL UNIQUE,
    profile_img VARCHAR(500) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- ROLES TABLE (It contains what are the roles available in this app)
CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);


-- TRIPS TABLE (It contains trip meta data)
CREATE TABLE trips (
    trip_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_name VARCHAR(100) NOT NULL,
    city_name VARCHAR(100),
    image_src TEXT,
    start_date DATE,
    end_date DATE,
    created_by INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE
);



-- USER_ROLES TABLES (It contains the users roles for the particular trip only)
CREATE TABLE user_roles (
    user_role_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    trip_id INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles (role_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE,
    UNIQUE (user_id, role_id, trip_id)
);


-- TRIP MEMBERS TABLES (It contains the details about trip members)
CREATE TABLE trip_members (
    trip_member_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    user_id INT NOT NULL,
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    UNIQUE (trip_id, user_id)
);



-- EXPENSE CATEGORY TABLE (It default table contains what are the expense category)
CREATE TABLE expense_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);


-- EXPENSES (It contains the expense details about the trips, we can filter particular trip amout by uisng trip id)
CREATE TABLE expenses (
    expense_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    paid_by INT NOT NULL,
    category_id INT NOT NULL,
    expense_date DATE,
    description TEXT,
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (paid_by) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (category_id) REFERENCES expense_category (category_id) ON UPDATE CASCADE ON DELETE RESTRICT
);




-- ROOMS (It contains the room details of the trip)
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    room_number VARCHAR(50),
    room_type ENUM("AC", "NON_AC") NOT NULL,
    max_capacity INT NOT NULL,
    hotel_name varchar(150), 
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE
);


-- ROOM_ASSIGNMENTS (It contains the room assignment details)
 CREATE TABLE room_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    trip_id INT NOT NULL,
    user_id INT NOT NULL,
    profile VARCHAR(255),

    FOREIGN KEY (room_id)
        REFERENCES rooms(room_id)
        ON DELETE CASCADE,

    FOREIGN KEY (trip_id, user_id)
        REFERENCES trip_members(trip_id, user_id)
        ON DELETE CASCADE,

    UNIQUE (trip_id, user_id)
);


-- VEHICLES (It contains the vehicle details)
CREATE TABLE vehicles (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    vehicle_name VARCHAR(255) NOT NULL,
    ac_non_ac ENUM('AC', 'NON_AC'),
    seating_capacity INT,
    driver_mobile VARCHAR(50),
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE
);


-- SEATS (It contains the particular members vehicle seat details)
CREATE TABLE seats (
    seat_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    seat_number VARCHAR(20) NOT NULL,
    user_id INT NULL,
    FOREIGN KEY (vehicle_id) REFERENCES vehicles (vehicle_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE SET NULL,
    UNIQUE (vehicle_id, seat_number)
);




-- NOTIFICATIONS (It contains the notification details)
CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    message VARCHAR(255),
    notify_time DATETIME,
    type_id INT NOT NULL,

    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (type_id) REFERENCES notification_types (trip_id) ON UPDATE CASCADE ON DELETE CASCADE

);

CREATE TABLE notification_types (
    type_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    type_code VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255) DEFAULT NULL,
);


-- NOTIFICATINS USERS (It contains user details of the notification)
CREATE TABLE notification_users (
    notification_user_id INT AUTO_INCREMENT PRIMARY KEY,
    notification_id INT NOT NULL,
    user_id INT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    read_at DATETIME NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    sender_id INT NOT NULL,
    FOREIGN KEY (sender_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (notification_id) REFERENCES notifications (notification_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE (notification_id, user_id)
);



--TRIP_INVITATION (It contains the trip invitation details)
CREATE TABLE trip_invitations (
    invitation_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    status ENUM('PENDING','ACCEPTED','DECLINED', 'CREATOR') DEFAULT 'PENDING',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(role_id),
    UNIQUE (trip_id, user_id)
);



-- SAFETY (It contains the safety details of the trip)
CREATE TABLE safety (
    safety_id INT AUTO_INCREMENT PRIMARY KEY,
    contact_name VARCHAR(255) NOT NULL,
    emergency_mobile_num VARCHAR(100),
    trip_id INT NOT NULL,
        
    FOREIGN KEY (trip_id) 
        REFERENCES trips(trip_id) 
        ON DELETE CASCADE
);


-- ITINERARY (It contains the schedule and activities for each trip day)
CREATE TABLE itinerary (
    itinerary_id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    itinerary_date DATE NOT NULL,
    day_number INT NOT NULL,
    FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE
);


--ITINERARY_DETAILS (It contains the itinerary activities including time slots and descriptions))
CREATE TABLE itinerary_details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    itinerary_id INT NOT NULL,
    start_time TIME,
    end_time TIME,
    description TEXT,
    FOREIGN KEY (itinerary_id) REFERENCES itinerary(itinerary_id) ON DELETE CASCADE
);



CREATE TABLE trip_polls (
    poll_id INT PRIMARY KEY AUTO_INCREMENT,
    trip_id INT NOT NULL,
    question VARCHAR(255) NOT NULL,
    description TEXT,
    poll_type ENUM('FOOD','ROOM','VEHICLE','ACTIVITY','GENERAL') DEFAULT 'GENERAL',
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE CASCADE
);



CREATE TABLE trip_poll_options (
    option_id INT PRIMARY KEY AUTO_INCREMENT
    poll_id INT NOT NULL,
    option_text VARCHAR(255) NOT NULL,
    FOREIGN KEY (poll_id) REFERENCES trip_polls(poll_id) ON DELETE CASCADE
);



CREATE TABLE trip_poll_votes (
    vote_id INT PRIMARY KEY AUTO_INCREMENT,
    poll_id INT NOT NULL,
    option_id INT NOT NULL,
    user_id INT NOT NULL,
    voted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY unique_vote (poll_id, user_id),

    FOREIGN KEY (poll_id) REFERENCES trip_polls(poll_id) ON DELETE CASCADE,
    FOREIGN KEY (option_id) REFERENCES trip_poll_options(option_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);



-- DEFAUL VALUES
INSERT INTO roles (role_name)VALUES ('ORGANIZER'),('MEMBER'),('FINANCIAL_MANAGER'),('SUPER_ORGANIZER');
INSERT INTO expense_category(category_name) VALUES ('FOOD'), ('ACCOMMODATION'), ('TRAVEL'), ('OTHERS');
INSERT INTO notification_type (type_code, description) VALUES ('INVITATION_SENT','Notification when an invitation is sent'),('MEMBER_REMOVED','Notification when a member is removed'),('ROLE_UPDATED','Notification when a role is updated')















-- -- BALANCES (It contains amount of the each trip members)
-- CREATE TABLE balances (
--     balance_id INT AUTO_INCREMENT PRIMARY KEY,
--     trip_id INT NOT NULL,
--     user_id INT NOT NULL,
--     balance_amount DECIMAL(10, 2) NOT NULL,
--     FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE,
--     FOREIGN KEY (user_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
--     UNIQUE (trip_id, user_id)
-- );


-- -- FOOD_MENU (It contains the food menu details for the trip)
-- CREATE TABLE food_menu (
--     food_id INT AUTO_INCREMENT PRIMARY KEY,
--     trip_id INT NOT NULL,
--     food_name VARCHAR(150) NOT NULL,
--     veg_nonveg ENUM('VEG', 'NON_VEG') NOT NULL,
--     FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE
-- );


-- -- FOOD_ENTRIES (It contains the food details for the users in a trip)
-- CREATE TABLE food_entries (
--     food_entry_id INT AUTO_INCREMENT PRIMARY KEY,
--     food_id INT NOT NULL,
--     user_id INT NOT NULL,
--     amount DECIMAL(10, 2),
--     FOREIGN KEY (food_id) REFERENCES food_menu (food_id) ON UPDATE CASCADE ON DELETE CASCADE,
--     FOREIGN KEY (user_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE RESTRICT
-- );


-- -- PHOTOS (It contains the details about the phots)
-- CREATE TABLE photos (
--     photo_id INT AUTO_INCREMENT PRIMARY KEY,
--     trip_id INT NOT NULL,
--     user_id INT,
--     photo_url VARCHAR(255),
--     photo_date DATE,
--     FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE,
--     FOREIGN KEY (user_id) REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE SET NULL
-- );



-- -- ACTIVITIES (It contains the activites details, that happens during the trip)
-- CREATE TABLE activities (
--     activity_id INT AUTO_INCREMENT PRIMARY KEY,
--     trip_id INT NOT NULL,
--     activity_name VARCHAR(150) NOT NULL,
--     activity_type ENUM(
--         'INDOOR',
--         'OUTDOOR',
--         'TEAM',
--         'INDIVIDUAL'
--     ),
--     activity_date DATE,
--     activity_time TIME,
--     reward_type ENUM(
--         'NONE',
--         'CASH',
--         'GIFT',
--         'TROPHY'
--     ) DEFAULT 'NONE',
--     reward_description VARCHAR(255),
--     FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE
-- );


-- -- ACTIVITY_PARTICIPANTS (It contains the activity participants details)
-- CREATE TABLE activity_participants (
--     participant_id INT AUTO_INCREMENT PRIMARY KEY,
--     activity_id INT NOT NULL,
--     user_id INT NOT NULL,
--     FOREIGN KEY (activity_id) REFERENCES activities (activity_id) ON DELETE CASCADE,
--     FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE,
--     UNIQUE (activity_id, user_id)
-- );


-- -- LOCATIONS (It contains the location details to visit in the trip)
-- CREATE TABLE locations (
--     location_id INT AUTO_INCREMENT PRIMARY KEY,
--     trip_id INT NOT NULL,
--     name VARCHAR(150),
--     location_type ENUM(
--         'CITY',
--         'TEMPLE',
--         'BEACH',
--         'HILL',
--         'MUSEUM',
--         'PARK',
--         'HOTEL',
--         'OTHER'
--     ),
--     address VARCHAR(255),
--     visit_status ENUM(
--         'PLANNED',
--         'VISITED',
--         'SKIPPED'
--     ) DEFAULT 'PLANNED',
--     notes TEXT,
--     FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON UPDATE CASCADE ON DELETE CASCADE
-- );
