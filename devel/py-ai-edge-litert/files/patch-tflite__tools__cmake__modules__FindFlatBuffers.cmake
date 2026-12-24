diff --git tflite/tools/cmake/modules/FindFlatBuffers.cmake tflite/tools/cmake/modules/FindFlatBuffers.cmake
index 12c752c..ab74b30 100644
--- tflite/tools/cmake/modules/FindFlatBuffers.cmake
+++ tflite/tools/cmake/modules/FindFlatBuffers.cmake
@@ -13,16 +13,29 @@
 # See the License for the specific language governing permissions and
 # limitations under the License.
 
-# tensorflow-lite uses find_package for this package, so override the system
-# installation and build from source instead.
-include(flatbuffers)
-if(flatbuffers_POPULATED)
+# [freebsd] Prefer the system FlatBuffers installation (devel/flatbuffers).
+# find_package is invoked as find_package(FlatBuffers REQUIRED) from
+# tflite/CMakeLists.txt; CONFIG mode below cannot recurse into this module.
+find_package(flatbuffers CONFIG QUIET)
+if(TARGET flatbuffers::flatbuffers_shared)
   set(FLATBUFFERS_FOUND TRUE)
-  get_target_property(FLATBUFFERS_INCLUDE_DIRS flatbuffers INCLUDE_DIRECTORIES)
-  add_library(flatbuffers::flatbuffers ALIAS flatbuffers)
-  set(FLATBUFFERS_LIBRARIES flatbuffers)
-  set(FLATBUFFERS_PROJECT_DIR "${flatbuffers_SOURCE_DIR}" CACHE STRING
-    "Flatbuffers project dir"
-  )
+  get_target_property(FLATBUFFERS_INCLUDE_DIRS flatbuffers::flatbuffers_shared
+    INTERFACE_INCLUDE_DIRECTORIES)
+  if(NOT TARGET flatbuffers::flatbuffers)
+    add_library(flatbuffers::flatbuffers ALIAS flatbuffers::flatbuffers_shared)
+  endif()
+  set(FLATBUFFERS_LIBRARIES flatbuffers::flatbuffers_shared)
+  message(STATUS "Using system FlatBuffers: ${FLATBUFFERS_LIBRARIES}")
+else()
+  # Fallback: original upstream behaviour (build from source).
+  include(flatbuffers)
+  if(flatbuffers_POPULATED)
+    set(FLATBUFFERS_FOUND TRUE)
+    get_target_property(FLATBUFFERS_INCLUDE_DIRS flatbuffers INCLUDE_DIRECTORIES)
+    add_library(flatbuffers::flatbuffers ALIAS flatbuffers)
+    set(FLATBUFFERS_LIBRARIES flatbuffers)
+    set(FLATBUFFERS_PROJECT_DIR "${flatbuffers_SOURCE_DIR}" CACHE STRING
+      "Flatbuffers project dir"
+    )
+  endif()
 endif()
-
