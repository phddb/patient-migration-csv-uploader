class AddUniquePreferredContactIndexes < ActiveRecord::Migration[7.2]
  def change
    add_index :patient_emails, :patient_id,
              unique: true,
              where: "preferred = true",
              name: "index_patient_emails_on_patient_id_preferred"

    add_index :patient_phones, :patient_id,
              unique: true,
              where: "preferred = true",
              name: "index_patient_phones_on_patient_id_preferred"

    add_index :patient_addresses, :patient_id,
              unique: true,
              where: "preferred = true",
              name: "index_patient_addresses_on_patient_id_preferred"
  end
end
