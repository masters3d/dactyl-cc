union () {
  /* dsa */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  translate ([0.000, 0.000, -8.000]) {
                    union () {
                      translate ([0.000, 0.000, 4.000]) {
                        translate ([0.000, 0.000, -2.000]) {
                          linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.880) {
                            square (size = [18.400, 18.400], center = true);
                          }
                        }
                      }
                      translate ([0.000, 0.000, 8.000]) {
                        translate ([0.000, 0.000, -2.000]) {
                          linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.815) {
                            square (size = [16.200, 16.200], center = true);
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* dsa fill_in_cap_path */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  union () {
                    translate ([0.000, 0.000, -8.000]) {
                      union () {
                        translate ([0.000, 0.000, 4.000]) {
                          translate ([0.000, 0.000, -2.000]) {
                            linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.880) {
                              square (size = [18.400, 18.400], center = true);
                            }
                          }
                        }
                        translate ([0.000, 0.000, 8.000]) {
                          translate ([0.000, 0.000, -2.000]) {
                            linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.815) {
                              square (size = [16.200, 16.200], center = true);
                            }
                          }
                        }
                      }
                    }
                    translate ([0.000, 0.000, -11.000]) {
                      linear_extrude (height = 6.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 1.000) {
                        projection (cut = false) {
                          translate ([0.000, 0.000, -8.000]) {
                            union () {
                              translate ([0.000, 0.000, 4.000]) {
                                translate ([0.000, 0.000, -2.000]) {
                                  linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.880) {
                                    square (size = [18.400, 18.400], center = true);
                                  }
                                }
                              }
                              translate ([0.000, 0.000, 8.000]) {
                                translate ([0.000, 0.000, -2.000]) {
                                  linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.815) {
                                    square (size = [16.200, 16.200], center = true);
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  translate ([0.000, 0.000, -12.500]) {
                    union () {
                      translate ([0.000, 0.000, 6.250]) {
                        translate ([0.000, 0.000, -3.125]) {
                          linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                            square (size = [18.400, 18.400], center = true);
                          }
                        }
                      }
                      translate ([0.000, 0.000, 12.500]) {
                        translate ([0.000, 0.000, -3.125]) {
                          linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                            square (size = [17.200, 17.200], center = true);
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa edge left */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  rotate (a = -90.000, v = [0.000, 0.000, 1.000]) {
                    union () {
                      hull () {
                        translate ([0.000, 0.000, -12.500]) {
                          union () {
                            translate ([0.000, 0.000, 6.250]) {
                              translate ([0.000, 0.000, -3.125]) {
                                linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                  square (size = [18.400, 18.400], center = true);
                                }
                              }
                            }
                            translate ([0.000, 0.000, 12.500]) {
                              translate ([0.000, 0.000, -3.125]) {
                                linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                  square (size = [17.200, 17.200], center = true);
                                }
                              }
                            }
                          }
                        }
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                        translate ([0.000, 0.000, 1.200]) {
                          translate ([0.000, -6.600, 0.000]) {
                            cube (size = [ 13.200, 0.010, 0.010], center = true);
                          }
                        }
                        translate ([0.000, 6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa tall edge left */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  rotate (a = -90.000, v = [0.000, 0.000, 1.000]) {
                    union () {
                      hull () {
                        translate ([0.000, 0.000, -14.000]) {
                          union () {
                            translate ([0.000, 0.000, 7.000]) {
                              translate ([0.000, 0.000, -3.500]) {
                                linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                  square (size = [18.400, 18.400], center = true);
                                }
                              }
                            }
                            translate ([0.000, 0.000, 14.000]) {
                              translate ([0.000, 0.000, -3.500]) {
                                linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                  square (size = [17.200, 17.200], center = true);
                                }
                              }
                            }
                          }
                        }
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                        translate ([0.000, 0.000, 2.500]) {
                          translate ([0.000, -6.600, 0.000]) {
                            cube (size = [ 13.200, 0.010, 0.010], center = true);
                          }
                        }
                        translate ([0.000, 6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa edge right */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  rotate (a = 90.000, v = [0.000, 0.000, 1.000]) {
                    union () {
                      hull () {
                        translate ([0.000, 0.000, -12.500]) {
                          union () {
                            translate ([0.000, 0.000, 6.250]) {
                              translate ([0.000, 0.000, -3.125]) {
                                linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                  square (size = [18.400, 18.400], center = true);
                                }
                              }
                            }
                            translate ([0.000, 0.000, 12.500]) {
                              translate ([0.000, 0.000, -3.125]) {
                                linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                  square (size = [17.200, 17.200], center = true);
                                }
                              }
                            }
                          }
                        }
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                        translate ([0.000, 0.000, 1.200]) {
                          translate ([0.000, -6.600, 0.000]) {
                            cube (size = [ 13.200, 0.010, 0.010], center = true);
                          }
                        }
                        translate ([0.000, 6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa tall edge right */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  rotate (a = 90.000, v = [0.000, 0.000, 1.000]) {
                    union () {
                      hull () {
                        translate ([0.000, 0.000, -14.000]) {
                          union () {
                            translate ([0.000, 0.000, 7.000]) {
                              translate ([0.000, 0.000, -3.500]) {
                                linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                  square (size = [18.400, 18.400], center = true);
                                }
                              }
                            }
                            translate ([0.000, 0.000, 14.000]) {
                              translate ([0.000, 0.000, -3.500]) {
                                linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                  square (size = [17.200, 17.200], center = true);
                                }
                              }
                            }
                          }
                        }
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                        translate ([0.000, 0.000, 2.500]) {
                          translate ([0.000, -6.600, 0.000]) {
                            cube (size = [ 13.200, 0.010, 0.010], center = true);
                          }
                        }
                        translate ([0.000, 6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa edge top */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  rotate (a = 180.000, v = [0.000, 0.000, 1.000]) {
                    union () {
                      hull () {
                        translate ([0.000, 0.000, -12.500]) {
                          union () {
                            translate ([0.000, 0.000, 6.250]) {
                              translate ([0.000, 0.000, -3.125]) {
                                linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                  square (size = [18.400, 18.400], center = true);
                                }
                              }
                            }
                            translate ([0.000, 0.000, 12.500]) {
                              translate ([0.000, 0.000, -3.125]) {
                                linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                  square (size = [17.200, 17.200], center = true);
                                }
                              }
                            }
                          }
                        }
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                        translate ([0.000, 0.000, 1.200]) {
                          translate ([0.000, -6.600, 0.000]) {
                            cube (size = [ 13.200, 0.010, 0.010], center = true);
                          }
                        }
                        translate ([0.000, 6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa tall edge top */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  rotate (a = 180.000, v = [0.000, 0.000, 1.000]) {
                    union () {
                      hull () {
                        translate ([0.000, 0.000, -14.000]) {
                          union () {
                            translate ([0.000, 0.000, 7.000]) {
                              translate ([0.000, 0.000, -3.500]) {
                                linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                  square (size = [18.400, 18.400], center = true);
                                }
                              }
                            }
                            translate ([0.000, 0.000, 14.000]) {
                              translate ([0.000, 0.000, -3.500]) {
                                linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                  square (size = [17.200, 17.200], center = true);
                                }
                              }
                            }
                          }
                        }
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                        translate ([0.000, 0.000, 2.500]) {
                          translate ([0.000, -6.600, 0.000]) {
                            cube (size = [ 13.200, 0.010, 0.010], center = true);
                          }
                        }
                        translate ([0.000, 6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa edge bottom */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  union () {
                    hull () {
                      translate ([0.000, 0.000, -12.500]) {
                        union () {
                          translate ([0.000, 0.000, 6.250]) {
                            translate ([0.000, 0.000, -3.125]) {
                              linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                square (size = [18.400, 18.400], center = true);
                              }
                            }
                          }
                          translate ([0.000, 0.000, 12.500]) {
                            translate ([0.000, 0.000, -3.125]) {
                              linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                square (size = [17.200, 17.200], center = true);
                              }
                            }
                          }
                        }
                      }
                      translate ([0.000, -6.600, 0.000]) {
                        cube (size = [ 13.200, 0.010, 0.010], center = true);
                      }
                      translate ([0.000, 0.000, 1.200]) {
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                      translate ([0.000, 6.600, 0.000]) {
                        cube (size = [ 13.200, 0.010, 0.010], center = true);
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa tall edge bottom */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  union () {
                    hull () {
                      translate ([0.000, 0.000, -14.000]) {
                        union () {
                          translate ([0.000, 0.000, 7.000]) {
                            translate ([0.000, 0.000, -3.500]) {
                              linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                square (size = [18.400, 18.400], center = true);
                              }
                            }
                          }
                          translate ([0.000, 0.000, 14.000]) {
                            translate ([0.000, 0.000, -3.500]) {
                              linear_extrude (height = 7.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                square (size = [17.200, 17.200], center = true);
                              }
                            }
                          }
                        }
                      }
                      translate ([0.000, -6.600, 0.000]) {
                        cube (size = [ 13.200, 0.010, 0.010], center = true);
                      }
                      translate ([0.000, 0.000, 2.500]) {
                        translate ([0.000, -6.600, 0.000]) {
                          cube (size = [ 13.200, 0.010, 0.010], center = true);
                        }
                      }
                      translate ([0.000, 6.600, 0.000]) {
                        cube (size = [ 13.200, 0.010, 0.010], center = true);
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* sa fill_in_cap_path disable_switch_z_offset */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  translate ([0.000, 0.000, 18.900]) {
                    union () {
                      translate ([0.000, 0.000, -12.500]) {
                        union () {
                          translate ([0.000, 0.000, 6.250]) {
                            translate ([0.000, 0.000, -3.125]) {
                              linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                square (size = [18.400, 18.400], center = true);
                              }
                            }
                          }
                          translate ([0.000, 0.000, 12.500]) {
                            translate ([0.000, 0.000, -3.125]) {
                              linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                square (size = [17.200, 17.200], center = true);
                              }
                            }
                          }
                        }
                      }
                      translate ([0.000, 0.000, -15.500]) {
                        linear_extrude (height = 6.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 1.000) {
                          projection (cut = false) {
                            translate ([0.000, 0.000, -12.500]) {
                              union () {
                                translate ([0.000, 0.000, 6.250]) {
                                  translate ([0.000, 0.000, -3.125]) {
                                    linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.935) {
                                      square (size = [18.400, 18.400], center = true);
                                    }
                                  }
                                }
                                translate ([0.000, 0.000, 12.500]) {
                                  translate ([0.000, 0.000, -3.125]) {
                                    linear_extrude (height = 6.250, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.767) {
                                      square (size = [17.200, 17.200], center = true);
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  /* dsa disable_switch_z_offset */
  rotate (a = 12.500, v = [0.000, 0.000, 1.000]) {
    translate ([1.500, -2.250, 4.000]) {
      translate ([12.500, -7.250, 30.000]) {
        rotate (a = -5.000, v = [0.000, 1.000, 0.000]) {
          rotate (a = 10.000, v = [1.000, 0.000, 0.000]) {
            rotate (a = 15.000, v = [0.000, 0.000, 1.000]) {
              translate ([0.000, 3.125, 0.000]) {
                rotate (a = -8.000, v = [1.000, 0.000, 0.000]) {
                  translate ([0.000, 0.000, 14.400]) {
                    translate ([0.000, 0.000, -8.000]) {
                      union () {
                        translate ([0.000, 0.000, 4.000]) {
                          translate ([0.000, 0.000, -2.000]) {
                            linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.880) {
                              square (size = [18.400, 18.400], center = true);
                            }
                          }
                        }
                        translate ([0.000, 0.000, 8.000]) {
                          translate ([0.000, 0.000, -2.000]) {
                            linear_extrude (height = 4.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, scale = 0.815) {
                              square (size = [16.200, 16.200], center = true);
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
