class CreatePatientsAndMigrations < ActiveRecord::Migration[7.2]
  def change
    create_table :patients do |t|
      t.string :uid, null: false
      t.string :health_identifier_number
      t.string :health_identifier_province
      t.string :first_name
      t.string :last_name
      t.string :middle_name
      t.date :date_of_birth
      t.string :sex

      t.timestamps
    end
    add_index :patients, :uid, unique: true

    create_table :patient_emails do |t|
      t.references :patient, null: false, foreign_key: true
      t.string :email, null: false
      t.boolean :preferred, null: false, default: false

      t.timestamps
    end
    add_index :patient_emails, [ :patient_id, :email ], unique: true

    create_table :patient_phones do |t|
      t.references :patient, null: false, foreign_key: true
      t.string :phone_number, null: false
      t.boolean :preferred, null: false, default: false

      t.timestamps
    end
    add_index :patient_phones, [ :patient_id, :phone_number ], unique: true

    create_table :patient_addresses do |t|
      t.references :patient, null: false, foreign_key: true
      t.string :address_1
      t.string :address_2
      t.string :city
      t.string :province
      t.string :postal_code
      t.boolean :preferred, null: false, default: false

      t.timestamps
    end
    add_index :patient_addresses,
              [ :patient_id, :address_1, :address_2, :city, :province, :postal_code ],
              unique: true,
              name: "index_patient_addresses_on_patient_and_fields"

    create_table :migration_results do |t|
      t.string :csv_filename, null: false
      t.string :status, null: false, default: "pending"
      t.integer :accepted_count, null: false, default: 0
      t.integer :rejected_count, null: false, default: 0
      t.integer :warning_count, null: false, default: 0
      t.text :error_message

      t.timestamps
    end

    create_table :migration_issues do |t|
      t.references :migration_result, null: false, foreign_key: true
      t.integer :row_number, null: false
      t.string :severity, null: false
      t.text :message, null: false
      t.jsonb :raw_payload

      t.timestamps
    end
    add_index :migration_issues, [ :migration_result_id, :severity ]
  end
end
