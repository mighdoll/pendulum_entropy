/// <reference types="wesl-plugin/suffixes" />
import "wgsl-play";
import "wgsl-edit";
import "../style.css";
import shaderProject from "../shaders/pendulum_entropy.wesl?link";

const editor = document.querySelector<any>("wgsl-edit")!;
editor.project = shaderProject;
