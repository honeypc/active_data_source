# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Authorization configures Pundit or CanCanCan integration
    # and supports attribute-level permissions.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     policy UserPolicy
    #
    #     attribute_permission :salary do
    #       readable_by :admin, :hr
    #       writable_by :hr
    #     end
    #   end
    module Authorization
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_policy_class,           instance_writer: false, default: nil
        class_attribute :_ads_skip_authorization,     instance_writer: false, default: false
        class_attribute :_ads_attribute_permissions,  instance_writer: false, default: {}
      end

      class_methods do
        # Set the Pundit policy class for this resource.
        # If not set, inferred from model name (e.g. User → UserPolicy).
        #
        # @param klass [Class, nil]
        def policy(klass = nil)
          if klass
            self._ads_policy_class = klass
          else
            _ads_policy_class || infer_policy_class
          end
        end

        # Skip authorization entirely for this resource (use carefully).
        def skip_authorization!
          self._ads_skip_authorization = true
        end

        # Returns true if authorization is skipped for this resource.
        # @return [Boolean]
        def skip_authorization?
          _ads_skip_authorization
        end

        # Declare attribute-level permissions.
        #
        # @param attribute [Symbol]
        # @param block     [Proc] DSL block with `readable_by`, `writable_by`
        def attribute_permission(attribute, &block)
          perm = AttributePermission.new(attribute.to_sym)
          perm.instance_eval(&block) if block
          _ads_attribute_permissions[attribute.to_sym] = perm
        end

        # Returns the permission config for an attribute, or nil.
        #
        # @param attribute [Symbol]
        # @return [AttributePermission, nil]
        def permission_for(attribute)
          _ads_attribute_permissions[attribute.to_sym]
        end

        private

        def infer_policy_class
          return nil unless respond_to?(:_ads_model) && _ads_model

          "#{_ads_model.name}Policy".safe_constantize
        end
      end

      # --------------------------------------------------------------------------
      # AttributePermission — stores role-based read/write permissions per attribute.
      # --------------------------------------------------------------------------
      class AttributePermission
        attr_reader :attribute, :readable_roles, :writable_roles

        def initialize(attribute)
          @attribute      = attribute
          @readable_roles = []
          @writable_roles = []
        end

        # @param roles [Array<Symbol>]
        def readable_by(*roles)
          @readable_roles = roles.flatten.map(&:to_sym)
        end

        # @param roles [Array<Symbol>]
        def writable_by(*roles)
          @writable_roles = roles.flatten.map(&:to_sym)
        end

        def readable_by?(role)
          readable_roles.empty? || readable_roles.include?(role.to_sym)
        end

        def writable_by?(role)
          writable_roles.empty? || writable_roles.include?(role.to_sym)
        end
      end
    end
  end
end
