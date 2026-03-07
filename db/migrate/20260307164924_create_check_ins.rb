class CreateCheckIns < ActiveRecord::Migration[8.1]
  def change
    create_table :check_ins do |t|
      t.references :user, null: false, foreign_key: true
      t.date :recorded_on, null: false
      t.decimal :glucose_mmol_l, precision: 4, scale: 1
      t.integer :systolic_bp
      t.integer :diastolic_bp
      t.decimal :weight_kg, precision: 5, scale: 1
      t.boolean :symptom_foot_numbness, null: false, default: false
      t.boolean :symptom_dizziness, null: false, default: false
      t.boolean :symptom_blurred_vision, null: false, default: false
      t.boolean :symptom_chest_pain, null: false, default: false
      t.boolean :symptom_shortness_of_breath, null: false, default: false
      t.text :notes

      t.timestamps
    end

    add_index :check_ins, [ :user_id, :recorded_on ], unique: true
  end
end
