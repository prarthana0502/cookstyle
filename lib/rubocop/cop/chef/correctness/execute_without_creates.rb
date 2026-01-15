# frozen_string_literal: true
#
# Copyright:: 2024, Chef Software Inc.
# Author:: Your Name
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
module RuboCop
  module Cop
    module Chef
      module Correctness
        # The execute resource in Chef should have a `creates` attribute to prevent
        # the resource from running every time the cookbook is applied. Without the
        # `creates` attribute, the execute block will run on every convergence,
        # which is inefficient and can cause unexpected behavior.
        #
        # @example
        #
        #   # bad
        #   execute 'install package' do
        #     command 'apt-get install my-package'
        #   end
        #
        #   # good
        #   execute 'install package' do
        #     command 'apt-get install my-package'
        #     creates '/usr/bin/my-package'
        #   end
        #
        class ExecuteWithoutCreates < Base
          MSG = 'execute resource should have a creates attribute to prevent the resource from running on every convergence.'
          RESTRICT_ON_SEND = [:execute].freeze

          def_node_matcher :execute_without_creates?, <<-PATTERN
            (block (send nil? :execute _) (args) (begin <!(send nil? :creates _) ...>))
          PATTERN

          def on_block(node)
            # Check if this is an execute block
            return unless node.method_name == :execute

            # Check if 'creates' attribute is present
            has_creates = node.body.children.any? do |child|
              child.is_a?(RuboCop::AST::Node) &&
                child.type == :send &&
                child.method_name == :creates
            end

            add_offense(node) unless has_creates
          end
        end
      end
    end
  end
end
