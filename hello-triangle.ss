;; libraries at https://github.com/l0/chuminator/ (will bring over here later)
;; kenr1970's taken on Anton's OpenGL Handbook Hello Triangle

(import (chezscheme) (interop) (glfw) (gles3_1))

(assert (not (zero? (glfwInit))))
;; lower-left (-1,1) upper-right (1,1) wind-right
(define window
  (glfwCreateWindow 768 1024 "Hello Triangle"
    (make-ftype-nullptr GLFWmonitor)
    (make-ftype-nullptr GLFWwindow)))
(assert (not (ftype-nullptr? GLFWwindow window)))
(glfwMakeContextCurrent window)
(cstring->string (glGetString GL_RENDERER))
(cstring->string (glGetString GL_VERSION))
(glEnable GL_DEPTH_TEST)
(glDepthFunc GL_LESS)
(define width-ptr (create-ftype-instance int))
(define height-ptr (create-ftype-instance int))
(glfwGetWindowSize window width-ptr height-ptr)
(glfwWindowHint GLFW_SAMPLES 4)
(printf "~a ~a\n"
  (ftype-ref int () width-ptr)
  (ftype-ref int () height-ptr))

(define-array GLfloatA GLfloat GLfloatA-size 18)

(define points
  (make-ftype-pointer GLfloatA
    (foreign-alloc
      (ftype-sizeof GLfloatA))))

(ftype-set! GLfloatA (0)  points  0.0)
(ftype-set! GLfloatA (1)  points  0.5)
(ftype-set! GLfloatA (2)  points  0.0)
(ftype-set! GLfloatA (3)  points  0.5)
(ftype-set! GLfloatA (4)  points  0.0)
(ftype-set! GLfloatA (5)  points  0.0)
(ftype-set! GLfloatA (6)  points -0.5)
(ftype-set! GLfloatA (7)  points  0.0)
(ftype-set! GLfloatA (8)  points  0.0)
(ftype-set! GLfloatA (9)  points -0.5)
(ftype-set! GLfloatA (10) points  0.0)
(ftype-set! GLfloatA (11) points  0.0)
(ftype-set! GLfloatA (12) points  0.5)
(ftype-set! GLfloatA (13) points  0.0)
(ftype-set! GLfloatA (14) points  0.0)
(ftype-set! GLfloatA (15) points  0.0)
(ftype-set! GLfloatA (16) points -0.5)
(ftype-set! GLfloatA (17) points  0.0)

(define vbo-ptr (create-ftype-instance GLuint))

(ftype-set! GLuint () vbo-ptr 0)
(glGenBuffers 1 vbo-ptr)
(glBindBuffer GL_ARRAY_BUFFER
  (ftype-ref GLuint () vbo-ptr))
(glBufferData
  GL_ARRAY_BUFFER (ftype-sizeof GLfloatA)
  (ftype-pointer-address points) GL_STATIC_DRAW)

(define vao-ptr (create-ftype-instance GLuint))

(glGenVertexArrays 1 vao-ptr)
(glBindVertexArray (ftype-ref GLuint () vao-ptr))
(glEnableVertexAttribArray 0)
(glVertexAttribPointer 0 3 GL_FLOAT GL_FALSE 0 NULL)

(define vao1-ptr (create-ftype-instance GLuint))
(glGenVertexArrays 1 vao1-ptr)
(glBindVertexArray (ftype-ref GLuint () vao1-ptr))
(glEnableVertexAttribArray 0)
(glVertexAttribPointer 0 3 GL_FLOAT GL_FALSE 0 NULL)

(define vertex-shader-str
  (string-append
    "#version 130\n" 
    "in vec3 vp;"
    "void main () {"
    "  gl_Position = vec4 (vp.x, vp.y, vp.z, 1.0);"
    "}"))
(define vertex_shader-ptr
  (create-ftype-instance GLchar*))

(ftype-set! GLchar* ()
  vertex_shader-ptr 0
  (string->cstring vertex-shader-str))

(define vs (glCreateShader GL_VERTEX_SHADER))

(glShaderSource vs 1 vertex_shader-ptr
  (make-ftype-nullptr GLint))

(glCompileShader vs)

(define (make-fragment-shader-str r g b)
  (string-append
    "#version 130\n"
    "uniform vec4 input_colour;"
    "out vec4 frag_colour;"
    "void main () {"
    "  frag_colour = input_colour;"
    ;; "vec4 (" (number->string r) " , "
    ;;  (number->string g) " , " (number->string b) " , "
    ;; "1.0);
    "}"))

(define fragment_shader-ptr
  (create-ftype-instance GLchar*))

(ftype-set! GLchar* ()
  fragment_shader-ptr 0
  (string->cstring (make-fragment-shader-str 0.1 0.2 0.3)))

(define fs (glCreateShader GL_FRAGMENT_SHADER))

(glShaderSource fs 1 fragment_shader-ptr
  (make-ftype-nullptr GLint))

(glCompileShader fs)

(define shader_programme (glCreateProgram))

(glAttachShader shader_programme vs)
(glAttachShader shader_programme fs)
(glLinkProgram shader_programme)

(define fragment_shader-ptr1
  (create-ftype-instance GLchar*))

(ftype-set! GLchar* ()
  fragment_shader-ptr1 0
  (string->cstring (make-fragment-shader-str 0.0 1.0 1.0)))

(define fs1 (glCreateShader GL_FRAGMENT_SHADER))

(glShaderSource fs1 1 fragment_shader-ptr1
  (make-ftype-nullptr GLint))
(glCompileShader fs1)

(define shader_programme1 (glCreateProgram))

(glAttachShader shader_programme1 vs)
(glAttachShader shader_programme1 fs1)
(glLinkProgram shader_programme1)
(glfwWindowShouldClose window)
(glClearColor 0.1 0.1 0.1 1.0)
(glClear
  (fxlogor GL_COLOR_BUFFER_BIT GL_DEPTH_BUFFER_BIT))
(glUseProgram shader_programme)
(glBindVertexArray (ftype-ref GLuint () vao-ptr))
;; most recently bound (vertex-array shader-programme)
(glDrawArrays GL_TRIANGLES 0 3)

(define colour_loc
  (glGetUniformLocation shader_programme1
    (string->cstring "input_colour")))

(glUseProgram shader_programme1)
(glUniform4f colour_loc 1.0 0.0 0.0 1.0)
(glBindVertexArray (ftype-ref GLuint () vao1-ptr))
(glDrawArrays GL_TRIANGLES 3 3)
(glfwPollEvents)
(glfwSwapBuffers window)
