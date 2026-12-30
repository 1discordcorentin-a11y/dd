-- oink.industries
-- lua source: lua/zarev/vp/za0416/cmn_warp_main__foot_smoke04_copy1.lua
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
			K[28] = r13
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
			K[9] = r2
			if (not r11) then
				K[9] = 0
			end
			r2 = (r12 + r7)
			if r10 then
				r7 = (r13 * D[8][1])
				r5 = r7
			end
			K[15] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[28] = r5
			end
			if (not r10) then
				K[15] = 0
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
			K[21] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[11] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[13] = r14
			if (not r6) then
				K[13] = 0
			end
			if (not r6) then
				K[11] = 0
			end
			if (not r6) then
				K[21] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = (r4 * 2.0)
			r14 = A.RandomAttr[3]
			r11 = floor(r6)
			r6 = A.RandomAttr[2]
			r9 = (r3 + (-0.10999999940395355))
			r10 = (r11 < 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r11 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r13 = (0.0 - r5)
			r5 = (r13 + r11)
			r11 = (r3 >= 0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.20999999344348907))
			r7 = fma(0.962299165862749, r9, 1.5442700386047363)
			r12 = fma(2.3705996495842725, r9, 1.5629400014877319)
			r15 = fma(0.962299165862749, r9, 1.5442700386047363)
			r9 = (r14 * 2.0)
			r8 = (r3 >= 0.10999999940395355)
			r16 = (r8 and 1.0 or 0.0)
			r8 = floor(r9)
			r9 = fma(r10, 1.9580006705522572, 1.3288899660110474)
			r17 = fma(r10, 2.5158177858906323, 1.2862000465393066)
			r18 = fma(r10, 1.9580006705522572, 1.3288899660110474)
			r10 = (r6 * 2.0)
			r19 = fma(r11, 0.45822264736524693, 1.6404999494552612)
			r20 = floor(r10)
			r10 = fma(r11, (-0.55005552752389464), 1.7999999523162842)
			r21 = fma(r13, (-1.3288899660110474), 1.3288899660110474)
			r22 = fma(r13, (-1.2862000465393066), 1.2862000465393066)
			r23 = fma(r11, 0.45822264736524693, 1.6404999494552612)
			r11 = fma(r13, (-1.3288899660110474), 1.3288899660110474)
			r24 = (r3 + (-0.38999998569488525))
			r25 = (0.0 - r16)
			r26 = fma(r13, r25, r13)
			r13 = (r8 < 0.0)
			r25 = (r13 and 1.0 or 0.0)
			r13 = fma(r24, 0.20281955368433888, 1.7229800224304199)
			r27 = fma(r24, (-1.1767540522851931), 1.7009899616241455)
			r28 = fma(r24, 0.20281955368433888, 1.7229800224304199)
			r24 = fma(r9, r26, r21)
			r21 = (r4 + r6)
			r9 = (r6 + r14)
			r29 = (r8 > 0.0)
			r8 = (r29 and 1.0 or 0.0)
			r29 = fma(r17, r26, r22)
			r17 = (r20 < 0.0)
			r22 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, r26, r11)
			r11 = fma(r21, 0.5, (-0.5))
			r21 = fma(r9, 0.5, (-0.5))
			r9 = (r20 > 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r25)
			r25 = (r9 + r8)
			r8 = (r3 >= 0.20999999344348907)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r30 = (r21 * 0)
			r21 = (0.0 - r22)
			r22 = (r21 + r20)
			r20 = (r4 + r14)
			r21 = (r3 >= 0.38999998569488525)
			r31 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r9)
			r32 = fma(r16, r21, r16)
			r16 = (r1 * (-0.058893721300315914))
			r21 = fma(r8, 2.0, 0)
			r8 = fma(r30, 2.0, 0.052359879016876221)
			r30 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - r31)
			r33 = fma(r9, r20, r9)
			r20 = fma(r12, r32, r29)
			r12 = fma(r15, r32, r17)
			r15 = fma(r7, r32, r24)
			r7 = (r22 * 0)
			r22 = (r30 * 0)
			r30 = (r25 * 0)
			r25 = fma(r10, r33, r20)
			r20 = (r5 * 0)
			r5 = fma(r23, r33, r12)
			r12 = A.ScaleAttr[2]
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = fma(r22, 2.0, 0)
			r22 = fma(r19, r33, r15)
			r33 = exp2(r16)
			r16 = (r8 * r30)
			r19 = (r7 * r11)
			r15 = (r21 * r7)
			r7 = (r23 * r20)
			r10 = (r30 * r26)
			r30 = (0.0 - r3)
			r32 = fma(r31, r30, r31)
			r31 = (r20 * r18)
			r20 = fma(r19, (-2.0), r11)
			r11 = fma(r15, (-2.0), r21)
			r21 = fma(r16, (-2.0), r8)
			r8 = fma(r10, (-2.0), r26)
			r26 = fma(r13, r32, r22)
			r13 = fma(r31, (-2.0), r18)
			r18 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r14 + (-0.5))
			r14 = fma(r27, r32, r25)
			r27 = A.ScaleAttr[4]
			r25 = fma(r33, (-24.99998658896212), 24.99998658896212)
			r33 = fma(r18, 0, r20)
			r18 = fma(r4, 0, r8)
			r8 = fma(r7, (-2.0), r23)
			r23 = fma(r28, r32, r5)
			r28 = A.ScaleAttr[3]
			r5 = fma(r6, 0, r13)
			r6 = fma(r3, 0.98316997289657593, r14)
			r14 = (r1 + D[2][4])
			r1 = fma(r11, r25, r33)
			r33 = fma(r21, r25, r18)
			r18 = fma(r3, 1.8466999530792236, r23)
			r23 = fma(r8, r25, r5)
			r8 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r21 = (r6 * r12)
			r12 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r13 = (r14 * r14)
			r32 = fma(r3, 1.8466999530792236, r26)
			r3 = sin(r23)
			r26 = (r13 * 0)
			r13 = cos(r23)
			r23 = cos(r1)
			K[30] = (r21 * D[3][3])
			r21 = sin(r1)
			r1 = (r2 * r32)
			r32 = cos(r33)
			r2 = (r18 * r28)
			r18 = sin(r33)
			r33 = (r26 * 0.5)
			r28 = (r33 * 0)
			r33 = (r26 * 0.5)
			r7 = (r33 * 0)
			r33 = (r26 * 0.5)
			r26 = (r33 * (-1))
			K[22] = (r1 * D[3][2])
			r1 = fma(r14, r8, r7)
			K[7] = (r13 * r32)
			K[8] = (0.0 - r3)
			K[26] = (r2 * D[3][4])
			K[29] = (r13 * r23)
			r2 = (r23 * r32)
			r8 = (r21 * r18)
			r7 = (r23 * r18)
			r23 = (r21 * r32)
			K[12] = (r13 * r18)
			K[10] = fma(r3, r2, r8)
			K[14] = (r13 * r21)
			r13 = fma(r14, r25, r26)
			r26 = fma(r14, r5, r28)
			r14 = (0.0 - r23)
			K[17] = fma(r3, r7, r14)
			r14 = fma(r1, r27, r12)
			r1 = (0.0 - r7)
			K[20] = fma(r3, r23, r1)
			K[18] = fma(r3, r8, r2)
			r3 = fma(r13, r27, r6)
			r13 = (r14 * D[4][1])
			r6 = (r14 * D[6][1])
			r2 = (r14 * D[5][1])
			r14 = fma(r26, r27, r11)
			r11 = fma(r3, D[4][2], r13)
			r13 = fma(r3, D[5][2], r2)
			r2 = fma(r14, D[4][3], r11)
			r11 = fma(r3, D[6][2], r6)
			r6 = fma(r14, D[5][3], r13)
			K[16] = (r2 + D[4][4])
			K[19] = (r6 + D[5][4])
			r6 = fma(r14, D[6][3], r11)
			K[25] = (r6 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[30] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[8])
			r9 = fma(r8, K[7], r6)
			r6 = (K[26] * r7)
			r7 = (r5 * K[29])
			r10 = fma(r8, K[10], r7)
			r7 = fma(K[12], r6, r9)
			r9 = (r5 * K[14])
			r11 = (0.0 * r5)
			r5 = fma(K[17], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[20], r9)
			r9 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r10 * K[15])
			r11 = fma(K[18], r6, r7)
			r7 = (r10 * K[24])
			r12 = fma(0.0, r6, r9)
			r9 = fma(r8, K[27], r5)
			r5 = (0.0 + r11)
			r11 = fma(r8, K[23], r7)
			r7 = (r12 + 1.0)
			r12 = fma(r5, K[21], r9)
			r9 = (r10 * K[28])
			r10 = fma(r5, K[11], r11)
			r11 = fma(K[16], r7, r12)
			r12 = fma(r8, K[9], r9)
			r9 = fma(K[19], r7, r10)
			r10 = (r11 * W[11][1])
			r8 = (r11 * W[10][1])
			r6 = (r11 * W[9][1])
			r13 = fma(r5, K[13], r12)
			r12 = (r11 * W[8][1])
			r11 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[9][2], r6)
			r6 = fma(K[25], r7, r13)
			r13 = fma(r9, W[8][2], r12)
			r12 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[10][3], r10)
			r10 = fma(r6, W[9][3], r8)
			r8 = fma(r6, W[8][3], r13)
			r13 = (r12 + W[11][4])
			r12 = (r11 + W[10][4])
			r11 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r3 = r10
			r2 = r11
			r1 = r12
			r4 = r13
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

