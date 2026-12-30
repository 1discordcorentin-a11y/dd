-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_muzzle__arc02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[21] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[11] = r9
			else
				K[11] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[10] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[21] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r4 + r2)
			r10 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = (r2 * 2.0)
			r6 = floor(r12)
			r12 = (r7 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.49000000953674316))
			r15 = (r11 * 2.0)
			r16 = fma(r12, 0.44897951984445372, 0.92000001668930054)
			r17 = floor(r15)
			r15 = fma(r12, 0.30981642256334996, 1)
			r18 = fma(r12, 0.44897951984445372, 0.92000001668930054)
			r12 = (0.0 - r13)
			r13 = (r12 + r7)
			r12 = (r3 + (-0.73000001907348633))
			r7 = fma(r14, 0.29166687362723059, 1.1399999856948853)
			r19 = fma(r14, 0.2424582742667884, 1.1518100500106812)
			r20 = (r6 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r14, 0.29166687362723059, 1.1399999856948853)
			r14 = (r6 > 0.0)
			r6 = (r14 and 1.0 or 0.0)
			r14 = fma(0.18518502166077097, r12, 1.2100000381469727)
			r22 = fma(0.37037004332154194, r12, 1.2100000381469727)
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r21)
			r21 = (r23 + r6)
			r23 = (r3 >= 0)
			r6 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.49000000953674316)
			r25 = (r23 and 1.0 or 0.0)
			r23 = fma(0.18518502166077097, r12, 1.2100000381469727)
			r12 = (0.0 - r24)
			r24 = (r12 + r17)
			r17 = fma(r6, (-0.92000001668930054), 0.92000001668930054)
			r12 = fma(r6, (-0.92000001668930054), 0.92000001668930054)
			r26 = (0.0 - r25)
			r27 = fma(r6, r26, r6)
			r26 = (r3 >= 0.73000001907348633)
			r28 = (r26 and 1.0 or 0.0)
			r26 = fma(r6, (-1), 1)
			r6 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r16, r27, r17)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r15, r27, r26)
			r15 = (r9 * 0)
			r9 = (r5 * 0)
			r5 = fma(r18, r27, r12)
			r27 = (0.0 - r28)
			r18 = fma(r25, r27, r25)
			r25 = (0.0 - r3)
			r27 = fma(r28, r25, r28)
			r28 = (r21 * 0)
			r21 = fma(r15, 2.0, 0)
			r15 = fma(r9, 2.0, 0)
			r9 = (r24 * 1)
			r24 = fma(r19, r18, r17)
			r19 = A.ScaleAttr[2]
			r17 = fma(r7, r18, r31)
			r7 = fma(r20, r18, r5)
			r20 = A.ScaleAttr[3]
			r5 = fma(r22, r27, r24)
			r22 = (r21 * r28)
			r24 = (r15 * r9)
			r18 = (r13 * 0)
			r13 = fma(r14, r27, r17)
			r14 = A.ScaleAttr[4]
			r17 = (r28 * r10)
			r28 = fma(r23, r27, r7)
			r27 = fma(r22, (-2.0), r21)
			r22 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r23 = fma(r24, (-2.0), r15)
			r24 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r25 = fma(r6, 2.0, 0)
			r6 = (r18 * r30)
			r12 = (r1 + D[2][4])
			r26 = (r9 * r29)
			r9 = fma(r17, (-2.0), r10)
			r10 = (r4 + (-0.5))
			r4 = (r25 * r18)
			r18 = fma(r6, (-2.0), r30)
			r6 = (r11 + (-0.5))
			r11 = fma(r26, (-2.0), r29)
			r26 = fma(r10, 6.2831854820251465, r9)
			r10 = (r2 + (-0.5))
			r2 = fma(r4, (-2.0), r25)
			r4 = fma(r6, 6.2831854820251465, r18)
			r18 = fma(r3, 1.2599999904632568, r13)
			r13 = fma(r3, 1.309999942779541, r5)
			r5 = fma(r10, 6.2831854820251465, r11)
			r11 = fma(r27, r1, r26)
			r27 = fma(r3, 1.2599999904632568, r28)
			r3 = fma(r2, r1, r4)
			r4 = (r12 * (-0.11247471066569367))
			r2 = exp2(r4)
			r4 = fma((-12.826839130869992), r2, 12.826839130869992)
			r2 = (0.0 - r4)
			r4 = (r12 + r2)
			r2 = (r4 * 13.333335452609928)
			r4 = (r2 * 0)
			r2 = (r4 * 0)
			r28 = (r4 * (-1))
			r26 = (r4 * 0)
			r4 = (r12 * (-0.11247471066569367))
			r12 = exp2(r4)
			r4 = fma(r12, (-13.333335452609928), 13.333335452609928)
			r12 = fma(r23, r1, r5)
			r1 = (r8 * r18)
			r18 = (r13 * r19)
			r19 = (r27 * r20)
			r27 = cos(r11)
			r20 = sin(r11)
			r11 = fma(r4, r22, r2)
			r2 = cos(r12)
			r22 = sin(r12)
			K[26] = (r1 * D[3][2])
			r1 = cos(r3)
			K[18] = (r18 * D[3][3])
			r18 = sin(r3)
			r3 = fma(r4, r21, r28)
			r28 = fma(r11, r14, r24)
			K[12] = (r19 * D[3][4])
			r19 = fma(r4, r7, r26)
			r4 = fma(r3, r14, r15)
			r15 = (r27 * r2)
			r3 = (r20 * r2)
			K[16] = (r1 * r27)
			r26 = (r20 * r22)
			K[13] = (r1 * r2)
			K[14] = (0.0 - r18)
			K[15] = (r1 * r20)
			r20 = (r27 * r22)
			K[28] = fma(r18, r15, r26)
			K[24] = (r1 * r22)
			r1 = (0.0 - r3)
			K[20] = fma(r18, r20, r1)
			r1 = (0.0 - r20)
			K[30] = fma(r18, r3, r1)
			r1 = fma(r19, r14, r31)
			K[19] = fma(r18, r26, r15)
			r18 = (r28 * D[4][1])
			r26 = (r28 * D[6][1])
			r15 = (r28 * D[5][1])
			r28 = fma(r4, D[4][2], r18)
			r18 = fma(r4, D[6][2], r26)
			r26 = fma(r4, D[5][2], r15)
			r15 = fma(r1, D[4][3], r28)
			r28 = fma(r1, D[5][3], r26)
			K[22] = (r15 + D[4][4])
			r15 = fma(r1, D[6][3], r18)
			K[25] = (r28 + D[5][4])
			K[17] = (r15 + D[6][4])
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[26] * r8)
			r8 = (K[18] * r5)
			r5 = (K[12] * r7)
			r7 = (r8 * K[14])
			r9 = (r8 * K[16])
			r10 = fma(r6, K[13], r7)
			r7 = (r8 * K[15])
			r11 = fma(r6, K[28], r9)
			r9 = fma(K[24], r5, r10)
			r10 = (0.0 * r8)
			r8 = fma(r6, K[30], r7)
			r7 = fma(K[20], r5, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(K[19], r5, r8)
			r8 = (r11 * K[29])
			r6 = fma(0.0, r5, r9)
			r9 = (r11 * K[8])
			r5 = fma(r10, K[23], r8)
			r8 = (0.0 + r7)
			r7 = (r11 * K[27])
			r11 = fma(r10, K[7], r9)
			r9 = (r6 + 1.0)
			r6 = fma(r8, K[21], r5)
			r5 = fma(r10, K[10], r7)
			r10 = fma(r8, K[11], r11)
			r11 = fma(K[22], r9, r6)
			r6 = fma(r8, K[9], r5)
			r8 = fma(K[25], r9, r10)
			r10 = (r11 * W[0][1])
			r5 = (r11 * W[2][1])
			r7 = (r11 * W[9][1])
			r12 = (r11 * W[1][1])
			r13 = fma(K[17], r9, r6)
			r6 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[1][2], r12)
			r12 = fma(r8, W[2][2], r5)
			r5 = fma(r13, W[0][3], r6)
			r6 = (r11 * W[3][1])
			r9 = fma(r13, W[9][3], r10)
			r10 = fma(r13, W[1][3], r7)
			r7 = fma(r13, W[2][3], r12)
			r12 = (r5 + W[0][4])
			r5 = fma(r8, W[3][2], r6)
			r6 = (r9 + W[9][4])
			r9 = (r10 + W[1][4])
			r10 = (r7 + W[2][4])
			r7 = (r12 * W[7][1])
			r14 = fma(r13, W[3][3], r5)
			r5 = (r12 * W[6][1])
			r12 = (r10 + 0)
			r10 = fma(r9, W[7][2], r7)
			r7 = (r14 + W[3][4])
			r14 = fma(r9, W[6][2], r5)
			r5 = fma(r12, W[7][3], r10)
			r10 = (r11 * W[11][1])
			r9 = (r11 * W[8][1])
			r11 = fma(r12, W[6][3], r14)
			r14 = fma(r7, W[7][4], r5)
			r5 = fma(r8, W[11][2], r10)
			r10 = (1.0 / r14)
			r14 = fma(r8, W[8][2], r9)
			r9 = fma(r7, W[6][4], r11)
			r7 = fma(r13, W[11][3], r5)
			r5 = fma(r13, W[8][3], r14)
			r13 = (r7 + W[11][4])
			r7 = (r9 * r10)
			r9 = (r5 + W[8][4])
			r5 = (r7 * r13)
			r4 = r9
			r3 = r6
			r1 = r5
			r2 = r13
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

