import mysql.connector
from mysql.connector import Error

mydb = mysql.connector.connect(
host="localhost",
user="root",
passwd="1234",
database="cmms"
)

cursor = mydb.cursor()

def main():

    print("< Campus Maintenance and Management System >")

    while True:
        print("Commands:")
        print("1. Insert tuple")
        print("2. Insert tuples (set-based)")
        print("3. Update tuple")
        print("4. Delete tuple")
        print("5. Run SQL query")
        print("6. Find scheduled cleaning activities")
        print("7. Exit")
        cmd = input("Enter a command number: ")

        if cmd == "1":
            insert()
        elif cmd == "2":
            insert_set()
        elif cmd == "3":
            update()
        elif cmd == "4":
            delete()
        elif cmd == "5":
            runSQL()
        elif cmd == "6":
            find()
        elif cmd == "7":
            mydb.close()
            break
        else:
            print("Unknown command.")
    
def insert():

    table = input("Enter the relation name: ")
    col = input("Enter the attribute names (separate by ,): ")
    cnum = len(col.split(","))
    vnum = ",".join(["%s"] * cnum)
    value = input("Enter the attribute values (separate by ,): ")
    value = tuple(p.strip() for p in value.split(","))
    sql = f"INSERT INTO {table} ({col}) VALUES ({vnum})"

    try:
        cursor.execute(sql,value)
        mydb.commit()
        print("Inserted successfully!")
    except Error as e:
        print(f"Failed. Error: {e}")

def insert_set():

    table = input("Enter the relation name: ")
    col = input("Enter the attribute names (separate by ,): ")
    cnum = len(col.split(","))
    vnum = ",".join(["%s"] * cnum)
    values = []

    while True:
        value = input("Enter the attribute values (separate by ,) (blank to stop): ")
        if value == "":
            break
        parts = [p.strip() for p in value.split(",")]
        values.append(tuple(parts))

    sql = f"INSERT INTO {table} ({col}) VALUES ({vnum})"
    try:
        cursor.executemany(sql,values)
        mydb.commit()
        print("Inserted successfully!")
    except Error as e:
        print(f"Failed. Error: {e}")

def update():

    table = input("Enter the relation name: ")
    set = input("Enter the update (SQL Syntax): ")
    condition = input("Enter the update condition (SQL Syntax): ")
    sql = f"UPDATE {table} SET {set} WHERE {condition}"

    try:
        cursor.execute(sql)
        mydb.commit()
        print("Updated successfully!")
    except Error as e:
        print(f"Failed. Error: {e}")

def delete():

    table = input("Enter the relation name: ")
    condition = input("Enter the delete condition (SQL Syntax): ")
    sql = f"DELETE FROM {table} WHERE {condition}"

    try:
        cursor.execute(sql)
        mydb.commit()
        print("Deleted successfully!")
    except Error as e:
        print(f"Failed. Error: {e}")

def runSQL():
    try:
        while True:
            query = input("Enter your SQL query (or type 'exit' to quit):\n")
            if query.lower() == 'exit':
                break

            cursor.execute(query)

            if cursor.description:
                columns = [desc[0] for desc in cursor.description]
                rows = cursor.fetchall()
                print(" | ".join(columns))
                print("-" * 40)
                for row in rows:
                    print(" | ".join(str(item) for item in row))
            else:
                mydb.commit()
                print(f"Query OK, {cursor.rowcount} row(s) affected.")

    except Error as e:
        print(f"Error: {e}")

def find():
    try:
        building_ids_input = input("Enter building IDs (comma separated): ")
        building_ids = [int(bid.strip()) for bid in building_ids_input.split(",") if bid.strip().isdigit()]
        if not building_ids:
            print("No valid building IDs entered.")
            return

        start_date = input("Enter start date (YYYY-MM-DD): ").strip()
        end_date = input("Enter end date (YYYY-MM-DD): ").strip()

        building_ids_tuple = tuple(building_ids)
        if len(building_ids_tuple) == 1:
            building_ids_tuple = f"({building_ids_tuple[0]})"
        else:
            building_ids_tuple = str(building_ids_tuple)

        query = f"""
        SELECT
            ma.activity_id,
            ma.location,
            ma.start_date,
            ma.end_date,
            ma.status,
            b.building_id,
            r.room_number,
            r.type AS room_type,
            CASE
                WHEN EXISTS (
                    SELECT 1
                    FROM Uses u
                    JOIN Chemical ch ON u.chemical_id = ch.chemical_id
                    WHERE u.activity_id = ma.activity_id AND ch.hazardous_level = 'High'
                ) THEN 'Yes'
                ELSE 'No'
            END AS hazardous_chemicals_used
        FROM Maintenance_Activity ma
        JOIN Room r ON ma.location = CONCAT('Room ', r.room_number)
        JOIN Floor f ON r.floor_id = f.floor_id
        JOIN Building b ON f.building_id = b.building_id
        WHERE ma.type = 'Cleaning'
          AND ma.status = 'scheduled'
          AND b.building_id IN {building_ids_tuple}
          AND (
                (ma.start_date BETWEEN %s AND %s)
             OR (ma.end_date BETWEEN %s AND %s)
             OR (ma.start_date <= %s AND ma.end_date >= %s)
          )
        ORDER BY b.building_id, ma.start_date;
        """

        params = (start_date, end_date, start_date, end_date, start_date, end_date)
        cursor.execute(query, params)
        results = cursor.fetchall()

        if not results:
            print("No scheduled cleaning activities found for the given criteria.")
            return

        columns = [desc[0] for desc in cursor.description]
        print(" | ".join(columns))
        print("-" * 80)
        for row in results:
            print(" | ".join(str(item) for item in row))

    except Error as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    main()
