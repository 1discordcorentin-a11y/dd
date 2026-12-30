-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_muzzle__outline.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[12] = r5
			else
				K[12] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[9] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[25] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[20] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[28] = r12
			else
				K[28] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[20] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = (r4 * 2.0)
			r12 = floor(r6)
			r6 = A.RandomAttr[3]
			r11 = (r9 * 2.0)
			r2 = floor(r11)
			r11 = (r3 + 0)
			r13 = (r12 < 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = fma(r11, 2.4999999627470975, 0)
			r7 = fma(r11, 2.4999999627470975, 0)
			r8 = fma(r11, 2.4999999627470975, 0)
			r11 = (0.0 - r5)
			r5 = (r11 + r12)
			r12 = (r3 + (-0.40000000596046448))
			r11 = (r2 < 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.62999999523162842))
			r15 = (r2 > 0.0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = (r6 * 2.0)
			r16 = fma(0.95652190814172267, r12, 1)
			r17 = floor(r15)
			r15 = fma(0.48648633845449996, r11, 1.2200000286102295)
			r18 = (0.0 - r14)
			r14 = (r18 + r2)
			r18 = (r4 + r9)
			r2 = fma(0.95652190814172267, r12, 1)
			r19 = fma(0.95652190814172267, r12, 1)
			r12 = (r4 + r6)
			r20 = (r9 + r6)
			r21 = fma(0.48648633845449996, r11, 1.2200000286102295)
			r22 = fma(r18, 0.5, (-0.5))
			r18 = fma(0.48648633845449996, r11, 1.2200000286102295)
			r11 = fma(r12, 0.5, (-0.5))
			r12 = fma(r20, 0.5, (-0.5))
			r20 = (r1 * (-0.15200313166341733))
			r23 = (r22 * 0)
			r22 = (r17 < 0.0)
			r24 = (r22 and 1.0 or 0.0)
			r22 = (r17 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = (r11 * 0)
			r11 = (r3 >= 0)
			r25 = (r11 and 1.0 or 0.0)
			r11 = (r12 * 0)
			r12 = (r3 >= 0.40000000596046448)
			r26 = (r12 and 1.0 or 0.0)
			r12 = fma(r23, 2.0, 0)
			r23 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = (0.0 - r24)
			r24 = (r29 + r17)
			r17 = exp2(r20)
			r20 = (r3 >= 0.62999999523162842)
			r29 = (r20 and 1.0 or 0.0)
			r20 = fma(r25, 0, 0)
			r30 = fma(r25, 0, 0)
			r31 = fma(r25, 0, 0)
			r32 = (0.0 - r26)
			r33 = fma(r25, r32, r25)
			r25 = fma(r11, 2.0, 0.01745329238474369)
			r11 = fma(r22, 2.0, 0)
			r22 = (0.0 - r29)
			r32 = fma(r26, r22, r26)
			r26 = (r14 * 0)
			r14 = fma(r13, r33, r20)
			r20 = fma(r7, r33, r30)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r8, r33, r31)
			r8 = (r24 * 0)
			r24 = (r5 * 1)
			r5 = fma(r2, r32, r14)
			r2 = fma(r16, r32, r20)
			r16 = (0.0 - r3)
			r20 = fma(r29, r16, r29)
			r16 = fma(r19, r32, r30)
			r19 = (r12 * r26)
			r32 = (r25 * r8)
			r30 = fma(r21, r20, r5)
			r5 = A.ScaleAttr[2]
			r21 = fma(r15, r20, r2)
			r2 = A.ScaleAttr[4]
			r15 = fma(r18, r20, r16)
			r20 = A.ScaleAttr[3]
			r16 = (r26 * r23)
			r26 = (r24 * r28)
			r18 = (r8 * r27)
			r8 = fma(r19, (-2.0), r12)
			r12 = fma(r32, (-2.0), r25)
			r32 = fma(r16, (-2.0), r23)
			r23 = fma(r26, (-2.0), r28)
			r26 = fma(r18, (-2.0), r27)
			r18 = (r11 * r24)
			r24 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r17, (-9.9999976158147774), 9.9999976158147774)
			r17 = fma(r18, (-2.0), r11)
			r11 = fma(r24, 0, r32)
			r32 = fma(r4, 0, r23)
			r23 = fma(r6, 0, r26)
			r26 = (r1 + D[2][4])
			r1 = fma(r3, 1.3999999761581421, r21)
			r21 = fma(r3, 1.3999999761581421, r30)
			r30 = fma(r8, r9, r11)
			r8 = fma(r17, r9, r32)
			r17 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r6 = fma(r12, r9, r23)
			r12 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r4 = (r1 * r5)
			r5 = fma(r3, 1.3999999761581421, r15)
			r3 = sin(r8)
			r15 = cos(r30)
			r1 = sin(r30)
			K[16] = (r4 * D[3][3])
			r4 = cos(r8)
			r8 = (r10 * r21)
			r10 = cos(r6)
			r21 = sin(r6)
			r6 = (r5 * r20)
			K[26] = (r8 * D[3][2])
			r8 = ((-0.23446521317051744) * r26)
			r5 = exp2(r8)
			r8 = fma((-6.1531303535027346), r5, 6.1531303535027346)
			r5 = (0.0 - r8)
			r8 = (r5 + r26)
			r5 = (r8 * 6.6666677263049641)
			r8 = (r5 * 0)
			r5 = (r8 * 0)
			r20 = (r8 * 0)
			r30 = (r8 * 0.0010000000474974513)
			r8 = ((-0.23446521317051744) * r26)
			r26 = exp2(r8)
			r8 = fma(r26, (-6.6666677263049641), 6.6666677263049641)
			r26 = fma(r8, r17, r5)
			K[29] = (r6 * D[3][4])
			K[13] = (0.0 - r3)
			K[30] = (r4 * r10)
			K[10] = (r4 * r15)
			r6 = (r15 * r10)
			r5 = (r1 * r21)
			r17 = (r15 * r21)
			r15 = (r1 * r10)
			K[14] = fma(r3, r6, r5)
			K[15] = (r4 * r21)
			K[21] = (r4 * r1)
			r1 = fma(r8, r32, r20)
			r20 = (0.0 - r15)
			K[24] = fma(r3, r17, r20)
			r20 = (0.0 - r17)
			K[18] = fma(r3, r15, r20)
			r20 = fma(r26, r2, r12)
			r26 = fma(r1, r2, r23)
			r23 = fma(r8, r11, r30)
			K[27] = fma(r3, r5, r6)
			r6 = (r20 * D[4][1])
			r5 = (r20 * D[6][1])
			r3 = fma(r23, r2, r9)
			r9 = (r20 * D[5][1])
			r20 = fma(r26, D[4][2], r6)
			r6 = fma(r26, D[6][2], r5)
			r5 = fma(r26, D[5][2], r9)
			r26 = fma(r3, D[4][3], r20)
			r20 = fma(r3, D[5][3], r5)
			K[23] = (r26 + D[4][4])
			r26 = fma(r3, D[6][3], r6)
			K[19] = (r20 + D[5][4])
			K[17] = (r26 + D[6][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[26] * r6)
			r6 = (r5 * K[13])
			r9 = (K[29] * r7)
			r7 = fma(r8, K[30], r6)
			r6 = (r5 * K[10])
			r10 = fma(r8, K[14], r6)
			r6 = fma(K[15], r9, r7)
			r7 = (r5 * K[21])
			r11 = fma(K[24], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[18], r7)
			r7 = (0.0 * r5)
			r5 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(K[27], r9, r6)
			r6 = fma(0.0, r8, r7)
			r8 = fma(r5, K[9], r11)
			r11 = (0.0 + r12)
			r12 = (r10 * K[12])
			r7 = fma(0.0, r9, r6)
			r9 = (r10 * K[8])
			r10 = fma(r11, K[28], r8)
			r8 = fma(r5, K[25], r12)
			r12 = (r7 + 1.0)
			r7 = fma(r5, K[11], r9)
			r9 = fma(r11, K[7], r8)
			r8 = fma(K[23], r12, r10)
			r10 = fma(r11, K[20], r7)
			r7 = fma(K[19], r12, r9)
			r9 = (r8 * W[11][1])
			r11 = (r8 * W[10][1])
			r5 = (r8 * W[8][1])
			r6 = (r8 * W[9][1])
			r8 = fma(K[17], r12, r10)
			r12 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[10][2], r11)
			r11 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[9][2], r6)
			r6 = fma(r8, W[11][3], r12)
			r12 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[8][3], r11)
			r11 = fma(r8, W[9][3], r5)
			r5 = (r6 + W[11][4])
			r6 = (r12 + W[10][4])
			r12 = (r9 + W[8][4])
			r9 = (r11 + W[9][4])
			r3 = r12
			r4 = r9
			r1 = r6
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

