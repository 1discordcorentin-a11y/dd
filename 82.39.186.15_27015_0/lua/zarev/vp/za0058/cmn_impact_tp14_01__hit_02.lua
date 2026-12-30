-- oink.industries
-- lua source: lua/zarev/vp/za0058/cmn_impact_tp14_01__hit_02.lua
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
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r10 = sqrt(r9)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r5 > 0.0)
			r13 = (r10 > 0.0)
			r14 = mn(0.0, r2)
			r15 = r5
			r5 = r10
			if r11 then
				r10 = rsq(r8)
				r8 = r10
			else
				r8 = 0
			end
			r10 = r8
			if (not r11) then
				r10 = 0
			end
			K[13] = r10
			if r12 then
				r8 = rsq(r6)
				r4 = r8
			end
			r8 = r4
			if r13 then
				r4 = rsq(r9)
				r15 = r4
			end
			r4 = r15
			r15 = (r14 + (-0.0))
			r14 = clamp(r15, 0.0, 1.0)
			if (not r12) then
				r8 = 0
			end
			K[22] = r8
			if (not r13) then
				r4 = 0
			end
			K[8] = r4
			if (not r13) then
				r5 = 0
			end
			r15 = (r14 + r7)
			K[10] = r5
			if r11 then
				r5 = (r10 * D[8][1])
				K[27] = r5
			else
				K[27] = 0
			end
			if r11 then
				r5 = (r10 * D[9][1])
				K[24] = r5
			else
				K[24] = 0
			end
			if r12 then
				r5 = (r8 * D[8][2])
				K[14] = r5
			else
				K[14] = 0
			end
			if r12 then
				r5 = (r8 * D[9][2])
				K[23] = r5
			else
				K[23] = 0
			end
			if r13 then
				r5 = (r4 * D[8][3])
				r14 = r5
			else
				r14 = 0
			end
			K[20] = r14
			if r13 then
				r14 = (r4 * D[9][3])
				K[10] = r14
			end
			if r11 then
				r11 = (r10 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r12 = (r8 * D[10][2])
				K[22] = r12
			end
			if r13 then
				r12 = (r4 * D[10][3])
				K[8] = r12
			end
			if (not r13) then
				K[20] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r12 = (r2 * 2.0)
			r4 = floor(r12)
			r12 = A.RandomAttr[2]
			r8 = (r3 + (-0.12999999523162842))
			r11 = (r13 * 2.0)
			r10 = floor(r11)
			r11 = (r3 >= 0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r12 * 2.0)
			r5 = floor(r11)
			r11 = (r4 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (r10 < 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r4 > 0.0)
			r4 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r6 = fma(r14, 0, 0)
			r16 = (r5 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(0.34482752950806711, r8, 1.0700000524520874)
			r18 = (r5 > 0.0)
			r5 = (r18 and 1.0 or 0.0)
			r18 = fma(r11, 8.2307699361496685, 0)
			r19 = fma(r11, 8.2307699361496685, 0)
			r20 = fma(r11, 8.2307699361496685, 0)
			r11 = fma(0.34482752950806711, r8, 1.0700000524520874)
			r21 = (r2 + r12)
			r22 = (r12 + r13)
			r23 = (r2 + r13)
			r24 = fma(0.34482752950806711, r8, 1.0700000524520874)
			r8 = (r10 > 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r17)
			r17 = (r8 + r5)
			r8 = fma(r21, 0.5, (-0.5))
			r21 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = (0.0 - r7)
			r7 = (r23 + r4)
			r23 = (0.0 - r9)
			r9 = (r23 + r10)
			r23 = (r3 >= 0.12999999523162842)
			r10 = (r23 and 1.0 or 0.0)
			r23 = (r8 * 0)
			r8 = (r21 * 0)
			r21 = (r22 * 0)
			r22 = A.InitRotateAttr[1]
			r4 = A.InitRotateAttr[2]
			r5 = A.InitRotateAttr[3]
			r25 = fma(r14, 0, 0)
			r26 = fma(r14, 0, 0)
			r27 = (0.0 - r10)
			r28 = fma(r14, r27, r14)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r17 * 0)
			r17 = A.ScaleAttr[2]
			r14 = fma(r19, r28, r25)
			r25 = fma(r18, r28, r6)
			r6 = (0.0 - r3)
			r18 = fma(r10, r6, r10)
			r6 = A.ScaleAttr[3]
			r10 = fma(r20, r28, r26)
			r20 = fma(r23, 2.0, 0)
			r23 = fma(r8, 2.0, 0)
			r8 = (r9 * 0)
			r9 = fma(r21, 2.0, 0)
			r21 = fma(r11, r18, r25)
			r11 = (r7 * 0)
			r7 = fma(r16, r18, r14)
			r14 = fma(r24, r18, r10)
			r10 = (r20 * r27)
			r24 = fma(r3, 1.3700000047683716, r21)
			r21 = (r23 * r8)
			r18 = (r9 * r11)
			r16 = fma(r3, 1.3700000047683716, r7)
			r7 = fma(r3, 1.3700000047683716, r14)
			r3 = (r27 * r22)
			r27 = (r11 * r5)
			r11 = (r8 * r4)
			r8 = fma(r10, (-2.0), r20)
			r20 = fma(r21, (-2.0), r23)
			r21 = fma(r3, (-2.0), r22)
			r3 = fma(r27, (-2.0), r5)
			r5 = (r2 + (-0.5))
			r2 = (r13 + (-0.5))
			r13 = fma(r11, (-2.0), r4)
			r11 = (r12 + (-0.5))
			r12 = (r15 * r24)
			r24 = fma(r18, (-2.0), r9)
			r18 = fma(r2, 0, r3)
			r2 = A.ScaleAttr[4]
			r3 = fma(r5, 0, r21)
			r5 = fma(r11, 0, r13)
			r11 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r9 = (r1 + D[2][4])
			r15 = (r16 * r17)
			r16 = fma(r24, r1, r18)
			r18 = fma(r8, r1, r3)
			r3 = (r7 * r6)
			r6 = fma(r20, r1, r5)
			r5 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r7 = (r9 * r9)
			K[26] = (r15 * D[3][3])
			r15 = sin(r16)
			r8 = (r7 * 0)
			r7 = cos(r16)
			r16 = cos(r18)
			K[19] = (r12 * D[3][2])
			r12 = sin(r18)
			r18 = cos(r6)
			r24 = (r8 * 0.5)
			r17 = (r24 * (-1))
			r24 = sin(r6)
			r6 = (r8 * 0.5)
			r4 = (r6 * 0)
			r6 = (r8 * 0.5)
			r8 = (r6 * 0)
			K[15] = (r3 * D[3][4])
			K[17] = (0.0 - r15)
			K[28] = (r7 * r18)
			K[25] = (r7 * r16)
			r3 = (r16 * r18)
			r6 = (r12 * r24)
			r27 = (r16 * r24)
			K[30] = (r7 * r24)
			r24 = fma(r9, r11, r8)
			K[21] = fma(r15, r3, r6)
			r11 = (r12 * r18)
			K[7] = (r7 * r12)
			r7 = fma(r9, r13, r17)
			r17 = fma(r9, r21, r4)
			r4 = (0.0 - r11)
			K[29] = fma(r15, r27, r4)
			r4 = fma(r24, r2, r5)
			r24 = (0.0 - r27)
			K[11] = fma(r15, r11, r24)
			r11 = fma(r7, r2, r1)
			K[9] = fma(r15, r6, r3)
			r15 = (r4 * D[4][1])
			r3 = fma(r17, r2, r20)
			r2 = (r4 * D[6][1])
			r20 = fma(r11, D[4][2], r15)
			r15 = (r4 * D[5][1])
			r4 = fma(r11, D[6][2], r2)
			r2 = fma(r3, D[4][3], r20)
			r20 = fma(r11, D[5][2], r15)
			K[18] = (r2 + D[4][4])
			r2 = fma(r3, D[5][3], r20)
			r20 = fma(r3, D[6][3], r4)
			K[12] = (r2 + D[5][4])
			K[16] = (r20 + D[6][4])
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[19] * r6)
			r6 = (r5 * K[17])
			r9 = (K[15] * r7)
			r7 = fma(r8, K[28], r6)
			r6 = (r5 * K[25])
			r10 = fma(K[30], r9, r7)
			r7 = fma(r8, K[21], r6)
			r6 = (0.0 + r10)
			r10 = (r5 * K[7])
			r11 = fma(K[29], r9, r7)
			r7 = (r6 * K[27])
			r12 = (0.0 * r5)
			r5 = fma(r8, K[11], r10)
			r10 = (0.0 + r11)
			r11 = fma(0.0, r8, r12)
			r8 = fma(K[9], r9, r5)
			r5 = fma(r10, K[14], r7)
			r7 = (r6 * K[24])
			r12 = (0.0 + r8)
			r8 = fma(0.0, r9, r11)
			r9 = (r6 * K[13])
			r6 = fma(r10, K[23], r7)
			r7 = fma(r12, K[20], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r10, K[22], r9)
			r9 = fma(r12, K[10], r6)
			r6 = fma(K[18], r5, r7)
			r7 = fma(r12, K[8], r8)
			r8 = (r6 * W[11][1])
			r12 = (r6 * W[10][1])
			r10 = (r6 * W[9][1])
			r11 = fma(K[12], r5, r9)
			r9 = (r6 * W[8][1])
			r6 = fma(K[16], r5, r7)
			r5 = fma(r11, W[11][2], r8)
			r8 = fma(r11, W[10][2], r12)
			r12 = fma(r11, W[9][2], r10)
			r10 = fma(r11, W[8][2], r9)
			r11 = fma(r6, W[11][3], r5)
			r5 = fma(r6, W[10][3], r8)
			r8 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r5 + W[10][4])
			r5 = (r8 + W[9][4])
			r8 = (r12 + W[8][4])
			r2 = r8
			r3 = r5
			r1 = r11
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

