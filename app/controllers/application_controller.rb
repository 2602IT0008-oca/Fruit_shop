 # 追加
    # 各アクションの前に実行される。
    # 商品詳細ページ（products#show）を見た場合のみ、セッションに商品IDを記録する
       before_action :prepare_cart, if: :user_signed_in? 
  # ここまで

  # 省略
  
  # 記述済み↓
  protected

  # サインアップ時に name と admin_flg を許可
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :admin_flg])
  end

def after_sign_out_path_for(resource)
    session.delete(:cart_merged) # 追加 
    root_path
  end
  private
  # 最近見た商品をセッションに保存するメソッド
  def prepare_cart
     # セッションにカートがマージ済みであるか、または管理者ユーザの場合は何もしない
    return if session[:cart_merged] || current_user.admin_flg?
    # find_or_create_byは、指定した条件でレコードを検索し、存在しなければDBに新規作成するメソッド
    cart = Cart.find_or_create_by(user_id: current_user.id)
    return if !session[:cart]  # セッションのカートが空なら何もしない
    session[:cart].each do |item|
    # カート内に同じ商品がある場合は数量を更新ない場合は新規作成
      cart_item = cart.cart_items.find_or_initialize_by(product_id: item["id"])
      cart_item.quantity += item["count"].to_i # 数量を加算
      cart_item.save
    end
    session.delete(:cart)
    session[:cart_merged] = true  # セッションにマージ済みフラグを設定
  end
  end