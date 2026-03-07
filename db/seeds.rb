# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

User.find_or_create_by!(email: "clinician@demo.local") do |user|
  user.name = "Dr. Priya Shah"
  user.role = :clinician
end

[
  { name: "Jane Doe", email: "jane@demo.local" },
  { name: "Aisha Khan", email: "aisha@demo.local" },
  { name: "Tom Williams", email: "tom@demo.local" },
  { name: "Grace Chen", email: "grace@demo.local" }
].each do |attrs|
  User.find_or_create_by!(email: attrs.fetch(:email)) do |user|
    user.name = attrs.fetch(:name)
    user.role = :patient
  end
end
