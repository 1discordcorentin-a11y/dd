-- oink.industries
-- lua source: lua/zarev/vp/za0403/cmn_muzzle_tp02_00__ring_kurai.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.ScaleAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r5)
			r9 = mn(0.0, r4)
			r10 = sqrt(r8)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r13 = (r10 > 0.0)
			r14 = (r6 > 0.0)
			r15 = r7
			r7 = r6
			r6 = r10
			if r12 then
				r10 = rsq(r5)
				r15 = r10
			end
			r10 = (r9 + r2)
			r9 = r15
			if r13 then
				r15 = rsq(r8)
				r8 = r15
			else
				r8 = 0
			end
			r15 = r8
			if (not r12) then
				r9 = 0
			end
			K[24] = r9
			if (not r12) then
				r7 = 0
			end
			K[30] = r7
			if r14 then
				r7 = rsq(r11)
				r11 = r7
			else
				r11 = 0
			end
			r7 = r11
			if r12 then
				r11 = (r9 * D[8][1])
				r6 = r11
			end
			K[13] = r6
			if r12 then
				r6 = (r9 * D[9][1])
				K[30] = r6
			end
			if r13 then
				r6 = (r8 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[11] = r11
			if r13 then
				r11 = (r8 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[22] = r6
			if r12 then
				r6 = (r9 * D[10][1])
				K[24] = r6
			end
			if r13 then
				r6 = (r8 * D[10][2])
				r15 = r6
			end
			K[21] = r15
			if (not r12) then
				K[13] = 0
			end
			if (not r13) then
				K[21] = 0
			end
			if (not r13) then
				K[22] = 0
			end
			if (not r13) then
				K[11] = 0
			end
			if (not r14) then
				r7 = 0
			end
			K[18] = r7
			if r14 then
				r13 = (r7 * D[8][3])
				r12 = r13
			else
				r12 = 0
			end
			K[8] = r12
			if r14 then
				r12 = (r7 * D[9][3])
				K[20] = r12
			else
				K[20] = 0
			end
			if r14 then
				r12 = (r7 * D[10][3])
				K[18] = r12
			end
			if (not r14) then
				K[8] = 0
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = (r3 + 0)
			r15 = (r13 < 0.0)
			r6 = (r15 and 1.0 or 0.0)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = fma(r7, 2.7999996721744584, 1)
			r8 = fma(r7, 2.7999996721744584, 1)
			r9 = fma(r7, 2.7999996721744584, 1)
			r7 = (r14 * 2.0)
			r11 = (0.0 - r6)
			r6 = (r11 + r13)
			r13 = floor(r7)
			r7 = (r12 * 2.0)
			r11 = floor(r7)
			r7 = (r3 + (-0.46000000834465027))
			r2 = (r3 + (-0.20000000298023224))
			r5 = (r3 + (-0.73000001907348633))
			r16 = (r13 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r13 > 0.0)
			r13 = (r16 and 1.0 or 0.0)
			r16 = (r11 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, 2.3703702231984138, 1.9199999570846558)
			r19 = (r11 > 0.0)
			r11 = (r19 and 1.0 or 0.0)
			r19 = fma(r7, 2.3703702231984138, 1.9199999570846558)
			r20 = fma(1.3846154110671496, r2, 1.559999942779541)
			r21 = fma(1.3846154110671496, r2, 1.559999942779541)
			r22 = fma(1.3846154110671496, r2, 1.559999942779541)
			r2 = fma(r7, 2.3703702231984138, 1.9199999570846558)
			r7 = fma(r5, 1.6296299566784582, 2.559999942779541)
			r23 = fma(r5, 1.6296299566784582, 2.559999942779541)
			r24 = fma(r5, 1.6296299566784582, 2.559999942779541)
			r5 = (r3 >= 0)
			r25 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r17)
			r17 = (r5 + r13)
			r13 = (0.0 - r18)
			r18 = (r13 + r11)
			r11 = (r4 + r14)
			r13 = (r3 >= 0.20000000298023224)
			r5 = (r13 and 1.0 or 0.0)
			r13 = fma(r25, (-1), 1)
			r26 = fma(r25, (-1), 1)
			r27 = fma(r25, (-1), 1)
			r28 = (r3 >= 0.46000000834465027)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r11, 0.5, (-0.5))
			r11 = (0.0 - r5)
			r30 = fma(r25, r11, r25)
			r25 = (r14 + r12)
			r11 = (r4 + r12)
			r31 = (r3 >= 0.73000001907348633)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r29)
			r33 = fma(r5, r31, r5)
			r5 = fma(r15, r30, r13)
			r13 = (r28 * 0)
			r28 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r34 = fma(r25, 0.5, (-0.5))
			r25 = fma(r8, r30, r26)
			r26 = A.ScaleAttr[4]
			r8 = fma(r11, 0.5, (-0.5))
			r11 = fma(r9, r30, r27)
			r27 = fma(r20, r33, r5)
			r5 = (0.0 - r32)
			r20 = fma(r29, r5, r29)
			r5 = fma(r13, 2.0, 0)
			r13 = (r17 * 0)
			r17 = (r34 * 0)
			r34 = (r8 * 0)
			r8 = fma(r22, r33, r11)
			r11 = fma(r16, r20, r27)
			r27 = (r5 * r13)
			r16 = fma(r17, 2.0, 0)
			r17 = fma(r21, r33, r25)
			r25 = A.ScaleAttr[2]
			r21 = fma(r34, 2.0, 0)
			r34 = (r6 * 0)
			r6 = (r18 * 0)
			r18 = fma(r2, r20, r8)
			r2 = fma(r27, (-2.0), r5)
			r5 = fma(r19, r20, r17)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (r21 * r34)
			r20 = (r16 * r6)
			r19 = (r13 * r28)
			r13 = (r6 * r15)
			r6 = (r34 * r31)
			r34 = (0.0 - r3)
			r27 = fma(r32, r34, r32)
			r32 = fma(r17, (-2.0), r21)
			r21 = fma(r20, (-2.0), r16)
			r16 = fma(r19, (-2.0), r28)
			r28 = (r4 + (-0.5))
			r4 = fma(r23, r27, r5)
			r23 = A.ScaleAttr[3]
			r5 = fma(r13, (-2.0), r15)
			r15 = fma(r6, (-2.0), r31)
			r6 = (r12 + (-0.5))
			r12 = (r14 + (-0.5))
			r14 = fma(r7, r27, r11)
			r7 = fma(r28, 0, r16)
			r16 = fma(r24, r27, r18)
			r18 = fma(r3, 3, r4)
			r4 = fma(r6, 0, r15)
			r15 = fma(r12, 0, r5)
			r5 = (r1 + D[2][4])
			r12 = fma(r2, r1, r7)
			r2 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r24 = fma(r3, 3, r16)
			r16 = (r18 * r25)
			r25 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = fma(r32, r1, r4)
			r32 = fma(r21, r1, r15)
			r21 = (r5 * r5)
			r15 = fma(r3, 3, r14)
			K[29] = (r16 * D[3][3])
			r16 = cos(r12)
			r3 = sin(r12)
			r12 = (r21 * 0)
			r21 = cos(r28)
			r14 = sin(r28)
			r28 = (r10 * r15)
			r10 = cos(r32)
			r15 = sin(r32)
			r32 = (r24 * r23)
			r24 = (r12 * 0.5)
			r23 = (r24 * (-1))
			r24 = (r12 * 0.5)
			r1 = (r24 * 0)
			K[25] = (r28 * D[3][2])
			r28 = (r12 * 0.5)
			r12 = (r28 * 0)
			r28 = fma(r5, r2, r12)
			K[7] = (r21 * r16)
			r12 = (r16 * r10)
			r2 = (r3 * r15)
			K[26] = (r32 * D[3][4])
			K[27] = (r21 * r10)
			K[28] = (0.0 - r14)
			r32 = fma(r5, r7, r23)
			r7 = (r16 * r15)
			K[9] = fma(r14, r12, r2)
			r16 = (r3 * r10)
			K[12] = (r21 * r15)
			K[10] = (r21 * r3)
			r3 = fma(r28, r26, r25)
			K[16] = fma(r14, r2, r12)
			r2 = (0.0 - r16)
			K[14] = fma(r14, r7, r2)
			r2 = (0.0 - r7)
			K[19] = fma(r14, r16, r2)
			r2 = fma(r5, r6, r1)
			r6 = fma(r32, r26, r18)
			r18 = (r3 * D[4][1])
			r32 = fma(r2, r26, r27)
			r2 = (r3 * D[6][1])
			r27 = (r3 * D[5][1])
			r3 = fma(r6, D[4][2], r18)
			r18 = fma(r6, D[5][2], r27)
			r27 = fma(r32, D[4][3], r3)
			r3 = fma(r6, D[6][2], r2)
			r6 = fma(r32, D[5][3], r18)
			K[15] = (r27 + D[4][4])
			r27 = fma(r32, D[6][3], r3)
			K[17] = (r6 + D[5][4])
			K[23] = (r27 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[25] * r6)
			r6 = (r5 * K[28])
			r9 = (r5 * K[7])
			r10 = (K[26] * r7)
			r7 = fma(r8, K[27], r6)
			r6 = fma(r8, K[9], r9)
			r9 = fma(K[12], r10, r7)
			r7 = (r5 * K[10])
			r11 = fma(K[14], r10, r6)
			r6 = (0.0 + r9)
			r9 = (0.0 * r5)
			r5 = fma(r8, K[19], r7)
			r7 = (0.0 + r11)
			r11 = (r6 * K[13])
			r12 = fma(K[16], r10, r5)
			r5 = fma(0.0, r8, r9)
			r8 = fma(r7, K[11], r11)
			r11 = (r6 * K[30])
			r9 = (0.0 + r12)
			r12 = fma(0.0, r10, r5)
			r5 = (r6 * K[24])
			r6 = fma(r7, K[22], r11)
			r11 = fma(r9, K[8], r8)
			r8 = (r12 + 1.0)
			r12 = fma(r7, K[21], r5)
			r5 = fma(r9, K[20], r6)
			r6 = fma(K[15], r8, r11)
			r11 = fma(r9, K[18], r12)
			r12 = fma(K[17], r8, r5)
			r5 = (r6 * W[0][1])
			r9 = (r6 * W[2][1])
			r7 = fma(K[23], r8, r11)
			r8 = (r6 * W[1][1])
			r11 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r13 = fma(r12, W[0][2], r5)
			r5 = fma(r12, W[2][2], r9)
			r9 = (r6 * W[3][1])
			r14 = fma(r12, W[1][2], r8)
			r8 = fma(r12, W[9][2], r11)
			r11 = fma(r12, W[8][2], r10)
			r10 = fma(r7, W[0][3], r13)
			r13 = fma(r7, W[2][3], r5)
			r5 = fma(r7, W[1][3], r14)
			r14 = fma(r12, W[3][2], r9)
			r9 = fma(r7, W[9][3], r8)
			r8 = (r10 + W[0][4])
			r10 = (r13 + W[2][4])
			r13 = fma(r7, W[8][3], r11)
			r11 = (r5 + W[1][4])
			r5 = fma(r7, W[3][3], r14)
			r14 = (r8 * W[7][1])
			r15 = (r10 + 0.20000000298023224)
			r10 = (r8 * W[6][1])
			r8 = (r5 + W[3][4])
			r5 = fma(r11, W[7][2], r14)
			r14 = fma(r11, W[6][2], r10)
			r11 = (r6 * W[11][1])
			r6 = fma(r15, W[7][3], r5)
			r5 = fma(r15, W[6][3], r14)
			r15 = fma(r12, W[11][2], r11)
			r12 = fma(r8, W[7][4], r6)
			r6 = (1.0 / r12)
			r12 = fma(r8, W[6][4], r5)
			r5 = fma(r7, W[11][3], r15)
			r7 = (r13 + W[8][4])
			r13 = (r12 * r6)
			r12 = (r5 + W[11][4])
			r5 = (r9 + W[9][4])
			r9 = (r13 * r12)
			r3 = r7
			r4 = r5
			r1 = r9
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

