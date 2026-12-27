class User < ApplicationRecord
  has_many :rooms, dependent: :destroy
  has_many :reservations, dependent: :destroy

  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable

  has_one_attached :avatar

  validates :name, presence: true, length: { maximum: 50 }
  validates :introduction, length: { maximum: 500 }
end
