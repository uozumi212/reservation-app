class RoomsController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :search, :show ]
  before_action :set_room, only: [ :show ]
  before_action :set_owned_room, only: [ :edit, :update, :destroy ]

  def index
    @rooms = Room.order(created_at: :desc)
  end

  def search
    @search_area = params[:area].to_s.strip
    @search_keyword = params[:keyword].to_s.strip

    @rooms = Room.all

    if @search_area.present?
      area = Room.sanitize_sql_like(@search_area)

      @rooms = @rooms.where(
        "address LIKE ?",
        "%#{area}%"
      )
    end

    if @search_keyword.present?
      keyword = Room.sanitize_sql_like(@search_keyword)

      @rooms = @rooms.where(
        "name LIKE :keyword OR description LIKE :keyword",
        keyword: "%#{keyword}%"
      )
    end

    @rooms = @rooms.order(created_at: :desc)
    @rooms_count = @rooms.count

    render :index
  end

  def mine
    @rooms = current_user.rooms.order(created_at: :desc)
  end

  def show
    @reservation = current_user.reservations.build(room: @room) if current_user
  end

  def new
   @room = current_user.rooms.build
  end

  def create
    @room = current_user.rooms.build(room_params)

    if @room.save
      redirect_to @room, notice: "施設を登録しました"
    else
      flash.now[:alert] = "入力内容を確認してください"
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
    @room = Room.find(params[:id])
  end

  def set_owned_room
    @room = Room.find_by(id: params[:id])

    unless @room
      redirect_to rooms_path, alert: "施設が見つかりません"
      return
    end

    unless @room.user_id === current_user.id
      redirect_to room_path(@room), alert: "この施設を編集できる権限がありません"
    end
  end

  def room_params
    params.require(:room).permit(:name, :description, :price, :address, :image)
  end
end
