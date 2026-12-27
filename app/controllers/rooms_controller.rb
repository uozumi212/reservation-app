class RoomsController < ApplicationController
  before_action :authenticate_user!, excect: [:index, :search, :show]
  before_action :set_room, only: [:show]
  before_action :set_owned_room, only: [:edit, :update, :destroy]

  def index
    @rooms = Room.order(created_at: :desc)
  end

  def search
    @search_area = params[:area].to_s.strip

    @rooms = if @search_area.blank?
               Room.order(created_at: :desc)
             else
               area = Room.sanitize_sql_like(@search_area)
               Room.where("address LIKE ?", "%#{area}%").order(created_at: :desc)
             end

    @rooms_count = @rooms.count

    render :index
  end

  def mine
    @rooms = current_user.rooms.order(created_at: :desc)
  end

  def show
    @reservation = current_user&.reservations&.build(room: @room)
  end

  def new
   @room = current_user.rooms.build
  end

  def create
    @room = current_user.rooms.build(room_params)

    if @room.save
      redirect_to @room, notice: "施設を登録しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit

  end

  def update
    if @room.update(room_params)
      redirect_to @room, notice: "施設を更新しました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @room.destroy

    redirect_to rooms_path, notice: "施設を削除しました", status: :see_other
  end

  private

  def set_room
    @room = current_user.rooms.find(params[:id])
  end

  def set_owned_room
    @room = current_user.rooms.find(params[:id])
  end

  def room_params
    params.require(:room).permit(:name, :description, :price, :address, :image)
  end
end
