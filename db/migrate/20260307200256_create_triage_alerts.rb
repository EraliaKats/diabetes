class CreateTriageAlerts < ActiveRecord::Migration[8.1]
  def change
    create_table :triage_alerts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :check_in, null: true, foreign_key: true
      t.string :kind, null: false
      t.string :severity, null: false, default: "high"
      t.string :status, null: false, default: "open"
      t.string :recommended_action, null: false, default: "review"
      t.decimal :risk_score, precision: 3, scale: 2
      t.text :summary, null: false
      t.datetime :detected_at, null: false
      t.datetime :resolved_at

      t.timestamps
    end

    add_index :triage_alerts, [ :user_id, :status ]
    add_index :triage_alerts, [ :status, :severity ]
  end
end
