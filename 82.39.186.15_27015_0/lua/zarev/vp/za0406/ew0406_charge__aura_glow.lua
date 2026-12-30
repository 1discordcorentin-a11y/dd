-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_charge__aura_glow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r2)
			r9 = (r2 + r3)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = fma(r9, 0.5, (-0.5))
			r9 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = (r10 * 0)
			r10 = fma(r9, 0.5, (-0.5))
			r9 = fma(r11, 0.5, (-0.5))
			r11 = (r8 + r5)
			r5 = (D[9][1] * D[9][1])
			r8 = (r7 * 1)
			r7 = (r3 * 2.0)
			r13 = floor(r7)
			r7 = (r6 * 1)
			r6 = (r4 * 2.0)
			r14 = (D[8][1] * D[8][1])
			r15 = floor(r6)
			r6 = (r2 * 2.0)
			r16 = floor(r6)
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (D[10][1] * D[10][1])
			r17 = fma(D[8][2], D[8][2], r14)
			r14 = (r13 < 0.0)
			r18 = (r14 and 1.0 or 0.0)
			r14 = fma(D[10][2], D[10][2], r5)
			r5 = (r13 > 0.0)
			r13 = (r5 and 1.0 or 0.0)
			r5 = (r15 < 0.0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = (r15 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = (r16 < 0.0)
			r20 = (r6 and 1.0 or 0.0)
			r6 = fma(D[8][3], D[8][3], r17)
			r17 = (r16 > 0.0)
			r16 = (r17 and 1.0 or 0.0)
			r17 = fma(D[10][3], D[10][3], r14)
			r14 = (0.0 - r18)
			r18 = (r14 + r13)
			r13 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = r17
			r23 = sqrt(r6)
			r24 = (0.0 - r20)
			r20 = (r24 + r16)
			r16 = (0.0 - r19)
			r19 = (r16 + r15)
			r16 = (r10 * 0)
			r10 = sqrt(r5)
			r15 = (r9 * 0)
			r9 = (r18 * 0)
			r18 = fma(r12, 2.0, 0)
			r12 = (r19 * 0)
			r19 = fma(r16, 2.0, 0)
			r16 = fma(r15, 2.0, 0)
			r15 = (r20 * 0)
			r20 = sqrt(r17)
			r24 = (r1 + D[2][4])
			r25 = (r23 > 0.0)
			r23 = (r18 * r9)
			K[23] = (r10 > 0.0)
			r10 = (r12 * r14)
			r26 = (r9 * r13)
			r9 = (r15 * r21)
			r27 = (r19 * r12)
			r12 = (r16 * r15)
			r15 = fma(r23, (-2.0), r18)
			r18 = fma(r10, (-2.0), r14)
			r10 = fma(r26, (-2.0), r13)
			r26 = fma(r9, (-2.0), r21)
			r21 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r27, (-2.0), r19)
			r19 = fma(r12, (-2.0), r16)
			r12 = fma(r21, 6.2831854820251465, r18)
			r21 = fma(r3, 0.78539818525314331, r10)
			r10 = fma(r2, 0.78539818525314331, r26)
			r2 = A.ScaleAttr[4]
			K[16] = (r7 * D[3][3])
			K[14] = (r20 > 0.0)
			K[12] = (r8 * D[3][4])
			r8 = fma(r4, r1, r12)
			r4 = fma(r15, r1, r21)
			r21 = fma(r19, r1, r10)
			r19 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r15 = (r11 * 1)
			r11 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r7 = sin(r21)
			K[8] = (r15 * D[3][2])
			r15 = cos(r21)
			r21 = cos(r4)
			r26 = r4
			r3 = sin(r4)
			r4 = cos(r8)
			r18 = sin(r8)
			r8 = (r24 * (-0.15200313166341733))
			r16 = exp2(r8)
			r27 = fma((-9.4912190572137671), r16, 9.4912190572137671)
			r16 = (0.0 - r27)
			r27 = (r24 + r16)
			r16 = (r27 * 9.9999976158147774)
			r27 = (r16 * 0)
			r16 = (r27 * 0)
			r9 = (r27 * (-1))
			r13 = (r27 * 0)
			r27 = r8
			r8 = (r24 * (-0.15200313166341733))
			r24 = exp2(r8)
			r8 = fma(r24, (-9.9999976158147774), 9.9999976158147774)
			r24 = fma(r8, r19, r16)
			r16 = r24
			if r25 then
				r19 = rsq(r6)
				r27 = r19
			end
			K[13] = (r15 * r21)
			if K[23] then
				r19 = rsq(r5)
				r26 = r19
			end
			r19 = fma(r8, r1, r9)
			r9 = fma(r8, r10, r13)
			r10 = (r3 * r18)
			r13 = (r21 * r4)
			K[27] = (0.0 - r7)
			K[29] = (r15 * r4)
			r8 = (r21 * r18)
			r21 = (r3 * r4)
			K[17] = fma(r7, r13, r10)
			K[18] = (r15 * r18)
			K[20] = (r15 * r3)
			r15 = fma(r24, r2, r11)
			r11 = r8
			if K[14] then
				r24 = rsq(r17)
				r16 = r24
			end
			r24 = (0.0 - r21)
			K[11] = fma(r7, r8, r24)
			r24 = (0.0 - r8)
			K[30] = fma(r7, r21, r24)
			if r25 then
				r24 = (r27 * D[8][1])
				r11 = r24
			end
			K[21] = r11
			if (not r25) then
				K[21] = 0
			end
			K[24] = fma(r7, r10, r13)
			r13 = K[21]
			if K[23] then
				K[28] = (r26 * D[8][2])
			end
			r10 = fma(r19, r2, r12)
			r12 = (r15 * D[4][1])
			if r25 then
				r19 = (r27 * D[9][1])
				r22 = r19
			end
			K[26] = r22
			if K[14] then
				K[31] = (r16 * D[8][3])
			end
			if (not r25) then
				K[26] = 0
			end
			r22 = K[26]
			r19 = fma(r9, r2, r20)
			r20 = (r15 * D[5][1])
			r2 = fma(r10, D[4][2], r12)
			if r25 then
				r12 = (r27 * D[10][1])
				r13 = r12
			end
			K[7] = r13
			if K[23] then
				K[32] = (r26 * D[9][2])
			end
			if (not r25) then
				K[7] = 0
			end
			r25 = (r15 * D[6][1])
			r15 = fma(r10, D[5][2], r20)
			r20 = fma(r19, D[4][3], r2)
			if K[23] then
				K[25] = (r26 * D[10][2])
			end
			if K[14] then
				r26 = (r16 * D[9][3])
				r22 = r26
			end
			K[19] = r22
			if (not K[14]) then
				K[19] = 0
			end
			r22 = fma(r10, D[6][2], r25)
			r10 = fma(r19, D[5][3], r15)
			K[22] = (r20 + D[4][4])
			if K[14] then
				K[15] = (r16 * D[10][3])
			end
			r16 = fma(r19, D[6][3], r22)
			K[10] = (r10 + D[5][4])
			K[9] = (r16 + D[6][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0.5, r5)
			r5 = (K[16] * r8)
			r8 = (K[12] * r7)
			r7 = (K[8] * r6)
			r6 = r8
			r9 = (r5 * K[27])
			r10 = (r5 * K[13])
			r11 = fma(r7, K[29], r9)
			r9 = r11
			r12 = fma(r7, K[17], r10)
			r10 = fma(K[18], r8, r11)
			r11 = (r5 * K[20])
			r13 = (0.0 * r5)
			r5 = fma(K[11], r8, r12)
			r12 = (0.0 + r10)
			r10 = fma(r7, K[30], r11)
			r11 = fma(0.0, r7, r13)
			if K[23] then
				r9 = K[28]
			end
			r7 = r9
			if (not K[23]) then
				r7 = 0
			end
			r9 = (0.0 + r5)
			r5 = (r12 * K[21])
			r13 = fma(K[24], r8, r10)
			r10 = fma(0.0, r8, r11)
			r11 = r5
			r8 = r7
			r14 = fma(r9, r7, r5)
			if K[14] then
				r11 = K[31]
			end
			r7 = r11
			if (not K[14]) then
				r7 = 0
			end
			r11 = (0.0 + r13)
			if K[23] then
				r6 = K[32]
			end
			r13 = r6
			if (not K[23]) then
				r13 = 0
			end
			r6 = (r12 * K[26])
			r5 = fma(r11, r7, r14)
			r14 = r13
			if K[23] then
				r8 = K[25]
			end
			r7 = (r12 * K[7])
			r12 = r8
			r8 = fma(r9, r13, r6)
			if (not K[23]) then
				r12 = 0
			end
			r13 = (r10 + 1.0)
			if K[14] then
				r14 = K[15]
			end
			r10 = fma(r9, r12, r7)
			r12 = r14
			if (not K[14]) then
				r12 = 0
			end
			r14 = fma(r11, K[19], r8)
			r8 = fma(K[22], r13, r5)
			r5 = fma(r11, r12, r10)
			r10 = fma(K[10], r13, r14)
			r14 = (r8 * W[0][1])
			r11 = (r8 * W[1][1])
			r12 = (r8 * W[2][1])
			r7 = (r8 * W[9][1])
			r9 = fma(K[9], r13, r5)
			r5 = fma(r10, W[0][2], r14)
			r14 = fma(r10, W[1][2], r11)
			r11 = fma(r10, W[2][2], r12)
			r12 = (r8 * W[3][1])
			r13 = fma(r10, W[9][2], r7)
			r7 = fma(r9, W[0][3], r5)
			r5 = fma(r9, W[1][3], r14)
			r14 = fma(r9, W[2][3], r11)
			r11 = fma(r10, W[3][2], r12)
			r12 = fma(r9, W[9][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r5 + W[1][4])
			r5 = (r14 + W[2][4])
			r14 = fma(r9, W[3][3], r11)
			r11 = (r12 + W[9][4])
			r12 = (r13 * W[7][1])
			r6 = (r13 * W[6][1])
			r13 = (r5 + 0)
			r5 = (r14 + W[3][4])
			r14 = fma(r7, W[7][2], r12)
			r12 = fma(r7, W[6][2], r6)
			r7 = (r8 * W[11][1])
			r6 = (r8 * W[8][1])
			r8 = fma(r13, W[7][3], r14)
			r14 = fma(r13, W[6][3], r12)
			r13 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[8][2], r6)
			r6 = fma(r5, W[7][4], r8)
			r8 = fma(r5, W[6][4], r14)
			r5 = (1.0 / r6)
			r6 = fma(r9, W[11][3], r13)
			r13 = fma(r9, W[8][3], r7)
			r7 = (r6 + W[11][4])
			r6 = (r13 + W[8][4])
			r13 = (r8 * r5)
			r5 = (r13 * r7)
			r3 = r6
			r4 = r11
			r1 = r5
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

