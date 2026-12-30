-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_impact__hit_02.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[18] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[9][1])
				K[24] = r15
			else
				K[24] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[27] = r16
			if r11 then
				r16 = (r8 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[23] = r15
			if r11 then
				r15 = (r8 * D[10][2])
				r2 = r15
			end
			K[8] = r2
			if (not r11) then
				K[8] = 0
			end
			r2 = (r12 + r7)
			if r10 then
				r7 = (r13 * D[8][1])
				r5 = r7
			end
			K[17] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[18] = r5
			end
			if (not r10) then
				K[17] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[28] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[25] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[22] = r14
			if (not r6) then
				K[22] = 0
			end
			if (not r6) then
				K[25] = 0
			end
			if (not r6) then
				K[28] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = (r4 * 2.0)
			r14 = floor(r6)
			r6 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r9 = (r3 + 0)
			r10 = (r14 > 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r14 < 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r6 * 2.0)
			r13 = floor(r10)
			r10 = (r11 * 2.0)
			r7 = (0.0 - r14)
			r14 = (r7 + r5)
			r7 = floor(r10)
			r10 = (r3 >= 0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r13 < 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.090000003576278687))
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = fma(r9, 7.6666656732559604, 0.49000000953674316)
			r8 = fma(r9, 7.6666656732559604, 0.49000000953674316)
			r16 = fma(r9, 7.6666656732559604, 0.49000000953674316)
			r9 = (r4 + r6)
			r17 = fma(r10, 0.20879127249137885, 1.1799999475479126)
			r18 = (0.0 - r12)
			r12 = (r18 + r13)
			r18 = (r6 + r11)
			r13 = (r4 + r11)
			r19 = (r7 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r10, 0.20879127249137885, 1.1799999475479126)
			r21 = (r7 > 0.0)
			r7 = (r21 and 1.0 or 0.0)
			r21 = fma(r9, 0.5, (-0.5))
			r9 = fma(r18, 0.5, (-0.5))
			r18 = fma(r13, 0.5, (-0.5))
			r13 = fma(r10, 0.20879127249137885, 1.1799999475479126)
			r10 = fma(r5, (-0.49000000953674316), 0.49000000953674316)
			r22 = (0.0 - r20)
			r20 = (r22 + r7)
			r22 = (r3 >= 0.090000003576278687)
			r7 = (r22 and 1.0 or 0.0)
			r22 = (r21 * 0)
			r21 = (r9 * 0)
			r9 = (r18 * 0)
			r18 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r5, (-0.49000000953674316), 0.49000000953674316)
			r26 = fma(r5, (-0.49000000953674316), 0.49000000953674316)
			r27 = (0.0 - r7)
			r28 = fma(r5, r27, r5)
			r27 = fma(r22, 2.0, 0)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r21, 2.0, 0)
			r21 = (r20 * 0)
			r20 = fma(r15, r28, r25)
			r25 = fma(r8, r28, r26)
			r8 = (0.0 - r3)
			r26 = fma(r7, r8, r7)
			r8 = (r12 * 0)
			r12 = (r14 * 0)
			r14 = (r22 * r21)
			r7 = fma(r16, r28, r10)
			r10 = fma(r17, r26, r20)
			r17 = fma(r19, r26, r25)
			r25 = A.ScaleAttr[2]
			r19 = (r27 * r8)
			r20 = fma(r9, 2.0, 0)
			r9 = fma(r14, (-2.0), r22)
			r22 = (r8 * r18)
			r8 = (r12 * r24)
			r14 = (r21 * r23)
			r21 = fma(r19, (-2.0), r27)
			r27 = fma(r13, r26, r7)
			r13 = A.ScaleAttr[4]
			r26 = fma(r22, (-2.0), r18)
			r18 = fma(r8, (-2.0), r24)
			r24 = (r11 + (-0.5))
			r11 = (r20 * r12)
			r12 = (r4 + (-0.5))
			r4 = fma(r14, (-2.0), r23)
			r14 = A.ScaleAttr[3]
			r23 = (r6 + (-0.5))
			r6 = fma(r24, 0, r18)
			r24 = fma(r11, (-2.0), r20)
			r11 = fma(r12, 0, r26)
			r26 = fma(r23, 6.2831854820251465, r4)
			r4 = fma(r3, 1.3700000047683716, r17)
			r17 = (r1 + D[2][4])
			r23 = fma(r3, 1.3700000047683716, r10)
			r10 = fma(r3, 1.3700000047683716, r27)
			r3 = fma(r24, r1, r6)
			r24 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r12 = fma(r21, r1, r11)
			r21 = (r4 * r25)
			r25 = fma(r9, r1, r26)
			r1 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r4 = (r17 * r17)
			r11 = sin(r3)
			K[15] = (r21 * D[3][3])
			r21 = cos(r12)
			r20 = sin(r12)
			r12 = (r4 * 0)
			r4 = cos(r3)
			r3 = (r2 * r23)
			r23 = cos(r25)
			r2 = sin(r25)
			r25 = (r10 * r14)
			r10 = (r12 * 0.5)
			r14 = (r10 * (-1))
			r10 = (r12 * 0.5)
			r18 = (r10 * 0)
			K[10] = (r3 * D[3][2])
			r3 = (r12 * 0.5)
			r12 = (r3 * 0)
			r3 = fma(r17, r24, r12)
			K[30] = (0.0 - r11)
			K[14] = (r4 * r23)
			K[13] = (r25 * D[3][4])
			K[16] = (r4 * r21)
			r25 = (r21 * r23)
			r24 = (r20 * r2)
			r12 = (r21 * r2)
			r21 = (r20 * r23)
			K[21] = fma(r11, r25, r24)
			K[20] = (r4 * r2)
			K[7] = (r4 * r20)
			r20 = fma(r17, r6, r14)
			r14 = fma(r17, r27, r18)
			r27 = (0.0 - r21)
			K[29] = fma(r11, r12, r27)
			r27 = fma(r3, r13, r1)
			r1 = (0.0 - r12)
			K[11] = fma(r11, r21, r1)
			K[12] = fma(r11, r24, r25)
			r11 = fma(r20, r13, r9)
			r20 = (r27 * D[4][1])
			r9 = (r27 * D[6][1])
			r25 = (r27 * D[5][1])
			r27 = fma(r14, r13, r26)
			r13 = fma(r11, D[4][2], r20)
			r20 = fma(r11, D[5][2], r25)
			r25 = fma(r27, D[4][3], r13)
			r13 = fma(r11, D[6][2], r9)
			r11 = fma(r27, D[5][3], r20)
			K[26] = (r25 + D[4][4])
			K[9] = (r11 + D[5][4])
			r11 = fma(r27, D[6][3], r13)
			K[19] = (r11 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r8)
			r8 = (K[10] * r6)
			r6 = (r5 * K[30])
			r9 = fma(r8, K[14], r6)
			r6 = (K[13] * r7)
			r7 = (r5 * K[16])
			r10 = fma(r8, K[21], r7)
			r7 = fma(K[20], r6, r9)
			r9 = (r5 * K[7])
			r11 = fma(K[29], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[11], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[17])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[12], r6, r5)
			r5 = fma(r9, K[27], r11)
			r11 = (r10 * K[24])
			r7 = fma(0.0, r6, r12)
			r12 = (0.0 + r8)
			r8 = (r10 * K[18])
			r10 = fma(r9, K[23], r11)
			r11 = fma(r12, K[28], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r9, K[8], r8)
			r8 = fma(r12, K[25], r10)
			r10 = fma(K[26], r5, r11)
			r11 = fma(r12, K[22], r7)
			r12 = fma(K[9], r5, r8)
			r8 = (r10 * W[11][1])
			r7 = (r10 * W[10][1])
			r9 = (r10 * W[9][1])
			r6 = (r10 * W[8][1])
			r10 = fma(K[19], r5, r11)
			r5 = fma(r12, W[11][2], r8)
			r8 = fma(r12, W[10][2], r7)
			r7 = fma(r12, W[9][2], r9)
			r9 = fma(r12, W[8][2], r6)
			r6 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[10][3], r8)
			r8 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[8][3], r9)
			r10 = (r6 + W[11][4])
			r6 = (r5 + W[10][4])
			r5 = (r8 + W[9][4])
			r8 = (r7 + W[8][4])
			r4 = r8
			r3 = r5
			r1 = r6
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

