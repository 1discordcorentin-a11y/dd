-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew408_rock__sub_first_flash.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r8 = (r3 >= 0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = floor(r7)
			r7 = fma(r9, (-0.73000001907348633), 0.73000001907348633)
			r10 = (r5 * 2.0)
			r11 = (r4 + r5)
			r12 = floor(r10)
			r10 = (r2 * 2.0)
			r13 = floor(r10)
			r10 = (r5 + r2)
			r14 = (r3 + 0)
			r15 = (r12 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = (r4 + r2)
			r17 = (r8 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r13 < 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = fma(r14, 1.2999999523162842, 0.73000001907348633)
			r20 = (r13 > 0.0)
			r13 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r16)
			r16 = (r20 + r12)
			r20 = fma(r14, 1.2999999523162842, 0.73000001907348633)
			r14 = (0.0 - r19)
			r19 = (r14 + r13)
			r13 = (r16 * 0)
			r16 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r21 = (r8 > 0.0)
			r8 = (r21 and 1.0 or 0.0)
			r21 = (r2 + (-0.5))
			r2 = fma(r11, 0.5, (-0.5))
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, 0.5, (-0.5))
			r10 = (0.0 - r18)
			r18 = (r10 + r8)
			r8 = (r2 * 0)
			r2 = fma(r15, 0.5, (-0.5))
			r15 = (r11 * 0)
			r11 = fma(r9, (-0.73000001907348633), 0.73000001907348633)
			r10 = (0.0 - r3)
			r22 = fma(r9, r10, r9)
			r9 = fma(r8, 2.0, 0)
			r8 = (r2 * 0)
			r2 = (r18 * 0)
			r18 = fma(r17, r22, r11)
			r11 = fma(r15, 2.0, 0)
			r15 = (r19 * 0)
			r19 = (r9 * r13)
			r17 = (r13 * r16)
			r13 = fma(r8, 2.0, 0.01745329238474369)
			r8 = fma(r20, r22, r7)
			r7 = (r2 * r12)
			r20 = fma(r17, (-2.0), r16)
			r16 = (r11 * r15)
			r17 = fma(r3, 2.0299999713897705, r18)
			r18 = (r15 * r14)
			r15 = fma(r3, 2.0299999713897705, r8)
			r8 = A.ScaleAttr[2]
			r3 = fma(r7, (-2.0), r12)
			r12 = (r4 + (-0.5))
			r4 = (r13 * r2)
			r2 = fma(r19, (-2.0), r9)
			r9 = fma(r18, (-2.0), r14)
			r14 = (r5 + (-0.5))
			r5 = fma(r21, 6.2831840515136719, r3)
			r21 = fma(r4, (-2.0), r13)
			r13 = A.ScaleAttr[4]
			r4 = fma(r12, 0, r20)
			r12 = fma(r16, (-2.0), r11)
			r16 = fma(r14, 0, r9)
			r14 = (r1 + D[2][4])
			r9 = (r6 * r17)
			r6 = fma(r21, r1, r5)
			r21 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r11 = fma(r2, r1, r4)
			r4 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r3 = fma(r12, r1, r16)
			r12 = (r14 * r14)
			r16 = (r15 * r8)
			r8 = cos(r6)
			r15 = sin(r6)
			r6 = (r12 * 0)
			r12 = sin(r11)
			r1 = cos(r11)
			r11 = sin(r3)
			K[19] = (r9 * D[3][2])
			r9 = cos(r3)
			K[11] = (r16 * D[3][3])
			r16 = (r6 * 0.5)
			r3 = (r16 * 0)
			r16 = (r6 * 0.5)
			r18 = (r16 * (-1))
			r16 = (r6 * 0.5)
			r6 = (r16 * 0)
			r16 = fma(r14, r21, r3)
			r3 = (r12 * r11)
			K[15] = (r8 * r1)
			r21 = (r1 * r9)
			K[17] = (r8 * r9)
			K[18] = (0.0 - r15)
			r19 = (r1 * r11)
			r11 = (r12 * r9)
			K[8] = (r8 * r12)
			K[9] = fma(r15, r21, r3)
			r21 = fma(r14, r5, r18)
			r18 = fma(r16, r13, r4)
			r16 = (0.0 - r19)
			K[13] = fma(r15, r11, r16)
			r16 = fma(r14, r17, r6)
			r6 = fma(r21, r13, r2)
			r21 = (r18 * D[4][1])
			r2 = fma(r16, r13, r20)
			r20 = (r18 * D[5][1])
			r13 = fma(r6, D[4][2], r21)
			r21 = (r18 * D[6][1])
			r18 = fma(r6, D[5][2], r20)
			r20 = fma(r2, D[4][3], r13)
			r13 = fma(r6, D[6][2], r21)
			r21 = fma(r2, D[5][3], r18)
			K[10] = (r20 + D[4][4])
			r20 = fma(r2, D[6][3], r13)
			K[7] = (r21 + D[5][4])
			r21 = (K[10] * W[11][1])
			K[16] = (r20 + D[6][4])
			r20 = (K[10] * W[10][1])
			r13 = fma(K[7], W[11][2], r21)
			r21 = fma(K[7], W[10][2], r20)
			r20 = fma(K[16], W[11][3], r13)
			r13 = fma(K[16], W[10][3], r21)
			r21 = (r20 + W[11][4])
			r20 = (r13 + W[10][4])
			r13 = fma(0.0, r20, r21)
			r2 = (1.0 / r13)
			r13 = fma(0.0, r21, r20)
			r20 = (r13 * 1)
			r21 = (0.0 - r20)
			r20 = fma(r2, r21, 1)
			r21 = (0.0 - r20)
			r20 = (r13 + r21)
			r13 = (r2 * r20)
			r2 = (0.0 - W[18][2])
			r20 = fma(r13, W[18][4], r2)
			r13 = (1.0 / r20)
			r20 = (0.0 - W[18][3])
			r2 = fma(r13, r20, 0)
			r13 = (r2 * 0.33333333333333331)
			r2 = clamp(r13, 0.0, 1.0)
			K[14] = (r2 <= 0.0)
			if (not K[14]) then
			else
				K[12] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[11] * r8)
			r8 = (K[19] * r5)
			r5 = (r9 * K[18])
			r7 = (r9 * K[15])
			r6 = fma(r8, K[17], r5)
			r5 = (r9 * K[8])
			r9 = fma(r8, K[9], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[13], r5)
			r5 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r8 = (0.0 + r6)
			r6 = (r7 * W[13][1])
			r10 = fma(r5, W[12][2], r9)
			r9 = (r7 * W[14][1])
			r7 = fma(r5, W[13][2], r6)
			r6 = fma(r8, W[12][3], r10)
			r10 = fma(r5, W[14][2], r9)
			r9 = fma(r8, W[13][3], r7)
			r7 = (r6 + W[12][4])
			r6 = fma(r8, W[14][3], r10)
			r8 = (r9 + W[13][4])
			r9 = (K[10] + r7)
			r7 = (r6 + W[14][4])
			r6 = (K[7] + r8)
			r8 = (r9 * W[0][1])
			r10 = (r9 * W[1][1])
			r5 = (K[16] + r7)
			r7 = (r9 * W[2][1])
			r11 = (r9 * W[3][1])
			r12 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[1][2], r10)
			r10 = fma(r6, W[2][2], r7)
			r7 = fma(r5, W[0][3], r12)
			r12 = fma(r5, W[1][3], r8)
			r8 = fma(r6, W[3][2], r11)
			r11 = fma(r5, W[2][3], r10)
			r10 = (r7 + W[0][4])
			r7 = (r12 + W[1][4])
			r12 = fma(r5, W[3][3], r8)
			r8 = (r11 + W[2][4])
			r11 = (r9 * W[9][1])
			r13 = (r10 * W[7][1])
			r14 = (r10 * W[6][1])
			r10 = (r12 + W[3][4])
			r12 = (r8 + 1)
			r8 = fma(r7, W[7][2], r13)
			r13 = fma(r7, W[6][2], r14)
			r14 = (r9 * W[8][1])
			r7 = fma(r12, W[7][3], r8)
			r8 = fma(r12, W[6][3], r13)
			r12 = fma(r6, W[9][2], r11)
			r11 = (r9 * W[11][1])
			r9 = fma(r10, W[7][4], r7)
			r7 = fma(r6, W[8][2], r14)
			r14 = (1.0 / r9)
			r9 = fma(r5, W[9][3], r12)
			r12 = fma(r6, W[11][2], r11)
			r6 = fma(r10, W[6][4], r8)
			r10 = fma(r5, W[8][3], r7)
			r7 = (r9 + W[9][4])
			r9 = fma(r5, W[11][3], r12)
			r12 = (r10 + W[8][4])
			r10 = (r6 * r14)
			r6 = (r9 + W[11][4])
			r9 = (r10 * r6)
			r4 = r12
			r3 = r7
			r1 = r9
			r2 = r6
			if (not K[14]) then
			else
				r1 = K[12]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

