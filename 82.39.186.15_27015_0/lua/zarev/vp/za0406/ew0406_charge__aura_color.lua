-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_charge__aura_color.lua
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
			r10 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r12 * 0)
			r12 = (D[9][1] * D[9][1])
			r13 = (r7 * 1)
			r7 = (r3 * 2.0)
			r14 = floor(r7)
			r7 = (r8 + r5)
			r8 = (r6 * 1)
			r6 = (r4 * 2.0)
			r5 = fma(D[9][2], D[9][2], r12)
			r12 = floor(r6)
			r6 = (r2 * 2.0)
			r15 = (D[8][1] * D[8][1])
			r16 = floor(r6)
			r6 = (D[10][1] * D[10][1])
			r17 = fma(D[8][2], D[8][2], r15)
			r15 = fma(D[10][2], D[10][2], r6)
			r6 = (r14 < 0.0)
			r18 = (r6 and 1.0 or 0.0)
			r6 = (r14 > 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = (r12 < 0.0)
			r19 = (r6 and 1.0 or 0.0)
			r6 = (r12 > 0.0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = fma(D[9][3], D[9][3], r5)
			r5 = (r16 < 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = fma(D[8][3], D[8][3], r17)
			r17 = (r16 > 0.0)
			r16 = (r17 and 1.0 or 0.0)
			r17 = fma(D[10][3], D[10][3], r15)
			r15 = (0.0 - r18)
			r18 = (r15 + r14)
			r14 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = r17
			r23 = sqrt(r5)
			r24 = (0.0 - r20)
			r20 = (r24 + r16)
			r24 = (0.0 - r19)
			r19 = (r24 + r12)
			r12 = (r9 * 0)
			r9 = sqrt(r6)
			r24 = (r10 * 0)
			r10 = (r18 * 0)
			r18 = fma(r11, 2.0, 0)
			r11 = (r19 * 0)
			r19 = fma(r12, 2.0, 0)
			r12 = fma(r24, 2.0, 0)
			r24 = (r1 + D[2][4])
			r16 = (r20 * 0)
			r20 = sqrt(r17)
			r25 = (r23 > 0.0)
			r23 = (r18 * r10)
			K[24] = (r9 > 0.0)
			r9 = (r11 * r15)
			r26 = (r10 * r14)
			r10 = (r16 * r21)
			r27 = (r19 * r11)
			r11 = (r12 * r16)
			r16 = fma(r23, (-2.0), r18)
			r18 = fma(r9, (-2.0), r15)
			r9 = fma(r26, (-2.0), r14)
			r14 = fma(r10, (-2.0), r21)
			r10 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r27, (-2.0), r19)
			r27 = fma(r11, (-2.0), r12)
			K[26] = (r8 * D[3][3])
			r8 = fma(r10, 6.2831854820251465, r18)
			r18 = fma(r3, 0.78539818525314331, r9)
			r9 = fma(r2, 0.78539818525314331, r14)
			r2 = A.ScaleAttr[4]
			K[15] = (r13 * D[3][4])
			K[13] = (r20 > 0.0)
			r20 = fma(r4, r1, r8)
			r4 = fma(r16, r1, r18)
			r18 = fma(r27, r1, r9)
			r27 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r16 = (r7 * 1)
			r7 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r14 = sin(r18)
			K[11] = (r16 * D[3][2])
			r16 = cos(r18)
			r18 = cos(r4)
			r3 = r4
			r10 = sin(r4)
			r4 = cos(r20)
			r11 = r4
			r12 = sin(r20)
			r20 = (r24 * (-0.15200313166341733))
			r19 = exp2(r20)
			r20 = fma((-9.4912190572137671), r19, 9.4912190572137671)
			r19 = (0.0 - r20)
			r20 = (r24 + r19)
			r19 = (r20 * 9.9999976158147774)
			r20 = (r19 * 0)
			r19 = (r20 * 0)
			r21 = (r20 * (-1))
			r26 = (r20 * 0)
			r20 = (r24 * (-0.15200313166341733))
			r24 = exp2(r20)
			r20 = fma(r24, (-9.9999976158147774), 9.9999976158147774)
			r24 = fma(r20, r27, r19)
			r19 = r24
			if r25 then
				r27 = rsq(r5)
				r3 = r27
			end
			r27 = fma(r20, r1, r21)
			K[14] = (r16 * r18)
			r1 = (r10 * r12)
			r21 = (r18 * r4)
			K[8] = (0.0 - r14)
			K[23] = (r16 * r4)
			r5 = fma(r20, r9, r26)
			r9 = (r18 * r12)
			r18 = (r10 * r4)
			r4 = K[14]
			if K[24] then
				r20 = rsq(r6)
				r11 = r20
			end
			K[17] = fma(r14, r21, r1)
			K[19] = (r16 * r12)
			K[20] = (r16 * r10)
			r10 = (0.0 - r18)
			K[10] = fma(r14, r9, r10)
			r10 = (0.0 - r9)
			K[12] = fma(r14, r18, r10)
			if r25 then
				r18 = (r3 * D[8][1])
				r4 = r18
			end
			K[31] = r4
			if (not r25) then
				K[31] = 0
			end
			r4 = fma(r24, r2, r7)
			r7 = K[31]
			if K[13] then
				r24 = rsq(r17)
				r19 = r24
			end
			if K[24] then
				K[22] = (r11 * D[8][2])
			end
			K[28] = fma(r14, r1, r21)
			r21 = (r4 * D[5][1])
			r1 = fma(r27, r2, r8)
			if r25 then
				r8 = (r3 * D[9][1])
				r22 = r8
			end
			r8 = (r4 * D[6][1])
			r27 = (r4 * D[4][1])
			K[16] = r22
			if K[13] then
				K[30] = (r19 * D[8][3])
			end
			if (not r25) then
				K[16] = 0
			end
			r22 = K[16]
			r4 = fma(r5, r2, r13)
			r2 = fma(r1, D[4][2], r27)
			if r25 then
				r27 = (r3 * D[10][1])
				r7 = r27
			end
			K[7] = r7
			if (not r25) then
				K[7] = 0
			end
			if K[24] then
				K[32] = (r11 * D[9][2])
			end
			r25 = fma(r1, D[5][2], r21)
			r21 = fma(r4, D[4][3], r2)
			if K[24] then
				K[9] = (r11 * D[10][2])
			end
			if K[13] then
				r11 = (r19 * D[9][3])
				r22 = r11
			end
			K[29] = r22
			if (not K[13]) then
				K[29] = 0
			end
			r22 = fma(r1, D[6][2], r8)
			r1 = fma(r4, D[5][3], r25)
			K[27] = (r21 + D[4][4])
			if K[13] then
				K[25] = (r19 * D[10][3])
			end
			r19 = fma(r4, D[6][3], r22)
			K[21] = (r1 + D[5][4])
			K[18] = (r19 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r5 = (K[26] * r8)
			r8 = (K[15] * r7)
			r7 = r8
			r9 = (K[11] * r6)
			r6 = r9
			r10 = (r5 * K[8])
			r11 = (r5 * K[14])
			r12 = fma(r9, K[23], r10)
			r10 = fma(r9, K[17], r11)
			r11 = r12
			r13 = fma(K[19], r8, r12)
			r12 = (r5 * K[20])
			r14 = fma(K[10], r8, r10)
			if K[24] then
				r11 = K[22]
			end
			r10 = (0.0 + r13)
			r13 = fma(r9, K[12], r12)
			r12 = r11
			if (not K[24]) then
				r12 = 0
			end
			r11 = (0.0 + r14)
			r14 = (0.0 * r5)
			r5 = (r10 * K[31])
			r15 = fma(K[28], r8, r13)
			r13 = r12
			r16 = fma(0.0, r9, r14)
			r14 = fma(r11, r12, r5)
			if K[13] then
				r6 = K[30]
			end
			r5 = r6
			if (not K[13]) then
				r5 = 0
			end
			r6 = (0.0 + r15)
			r15 = fma(0.0, r8, r16)
			if K[24] then
				r7 = K[32]
			end
			r8 = r7
			if (not K[24]) then
				r8 = 0
			end
			r7 = (r10 * K[16])
			r16 = fma(r6, r5, r14)
			r5 = (r10 * K[7])
			r10 = r8
			if K[24] then
				r13 = K[9]
			end
			r14 = r13
			r13 = fma(r11, r8, r7)
			if (not K[24]) then
				r14 = 0
			end
			r8 = (r15 + 1.0)
			if K[13] then
				r10 = K[25]
			end
			r15 = fma(r11, r14, r5)
			r11 = r10
			if (not K[13]) then
				r11 = 0
			end
			r10 = fma(r6, K[29], r13)
			r13 = fma(K[27], r8, r16)
			r16 = fma(r6, r11, r15)
			r6 = fma(K[21], r8, r10)
			r10 = (r13 * W[0][1])
			r15 = (r13 * W[1][1])
			r11 = (r13 * W[2][1])
			r5 = (r13 * W[9][1])
			r14 = fma(K[18], r8, r16)
			r16 = fma(r6, W[0][2], r10)
			r10 = fma(r6, W[1][2], r15)
			r15 = fma(r6, W[2][2], r11)
			r11 = (r13 * W[3][1])
			r8 = fma(r6, W[9][2], r5)
			r5 = fma(r14, W[0][3], r16)
			r16 = fma(r14, W[1][3], r10)
			r10 = fma(r14, W[2][3], r15)
			r15 = fma(r6, W[3][2], r11)
			r11 = fma(r14, W[9][3], r8)
			r8 = (r5 + W[0][4])
			r5 = (r16 + W[1][4])
			r16 = (r10 + W[2][4])
			r10 = fma(r14, W[3][3], r15)
			r15 = (r11 + W[9][4])
			r11 = (r8 * W[7][1])
			r7 = (r8 * W[6][1])
			r8 = (r16 + 0)
			r16 = (r10 + W[3][4])
			r10 = fma(r5, W[7][2], r11)
			r11 = fma(r5, W[6][2], r7)
			r5 = (r13 * W[11][1])
			r7 = (r13 * W[8][1])
			r13 = fma(r8, W[7][3], r10)
			r10 = fma(r8, W[6][3], r11)
			r11 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[8][2], r7)
			r6 = fma(r16, W[7][4], r13)
			r13 = fma(r16, W[6][4], r10)
			r10 = (1.0 / r6)
			r6 = fma(r14, W[11][3], r11)
			r11 = fma(r14, W[8][3], r5)
			r5 = (r6 + W[11][4])
			r6 = (r11 + W[8][4])
			r11 = (r13 * r10)
			r13 = (r11 * r5)
			r3 = r6
			r4 = r15
			r1 = r13
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

