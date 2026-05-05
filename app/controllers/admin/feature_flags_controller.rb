module Admin
  class FeatureFlagsController < BaseController
    def index
      @features = Flipper.features
    end

    def create
      name = params[:feature_name]&.strip&.downcase&.gsub(/\s+/, "_")
      if name.present? && name.match?(/\A[a-z][a-z0-9_]*\z/)
        Flipper.add(name)
        redirect_to admin_feature_flags_path, notice: "Feature flag \"#{name}\" criada com sucesso."
      else
        redirect_to admin_feature_flags_path, alert: "Nome invalido. Use apenas letras minusculas, numeros e underscores."
      end
    end

    def update
      feature = Flipper[params[:id]]
      if params[:enabled] == "true"
        feature.enable
      else
        feature.disable
      end
      redirect_to admin_feature_flags_path, notice: "Feature flag atualizada com sucesso."
    end

    def destroy
      feature = Flipper[params[:id]]
      feature.remove
      redirect_to admin_feature_flags_path, notice: "Feature flag removida com sucesso."
    end
  end
end
